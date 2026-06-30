import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/department_catalog.dart';
import 'employee_seed_data.dart';

/// Populates Firestore with a realistic MetaLabs Tech demo dataset so every
/// module has content out of the box. Safe to run repeatedly — each collection
/// is only seeded when empty, and sample employees use deterministic IDs.
class SeedService {
  SeedService(this._db);

  final FirebaseFirestore _db;

  Future<bool> _isEmpty(String collection) async {
    final snap = await _db.collection(collection).limit(1).get();
    return snap.docs.isEmpty;
  }

  Future<String> seedAll({
    required String currentUid,
    required String currentName,
    required String currentEmail,
  }) async {
    final log = <String>[];
    final errors = <String>[];

    // Each section runs independently so one failure (e.g. a permissions
    // hiccup) never blocks the remaining modules from being populated.
    await _run(errors, 'departments', () => _seedDepartments(log));
    List<SeededPerson> employees = buildEmployeeSeed();
    await _run(errors, 'team', () async {
      employees = await _seedEmployees(log);
    });
    await _run(
      errors,
      'dept-wire',
      () => _wireDepartmentsToRoster(employees, log),
    );
    final allPeople = [
      ...employees,
      SeededPerson(
        uid: currentUid,
        name: currentName,
        department: 'Leadership',
        departmentId: 'dept_leadership',
        designation: 'Founder & CEO',
        email: currentEmail,
        phone: '',
        joined: DateTime.now(),
      ),
    ];
    await _run(errors, 'payroll', () => _seedPayslips(log, allPeople));
    await _run(errors, 'projects', () => _seedProjects(log, employees));
    await _run(errors, 'pulse', () => _seedPulse(log, employees, currentName));
    await _run(errors, 'performance', () => _seedPerformance(log, employees));
    await _run(errors, 'recruitment', () => _seedRecruitment(log));
    await _run(errors, 'gigs', () => _seedGigs(log, currentUid, currentName));
    await _run(
      errors,
      'announcements',
      () => _seedAnnouncements(log, currentName),
    );
    await _run(errors, 'holidays', () => _seedHolidays(log));
    await _run(errors, 'notices', () => _seedNotices(log));
    await _run(
      errors,
      'notifications',
      () => _seedNotifications(log, currentUid),
    );

    final buffer = StringBuffer();
    if (log.isEmpty && errors.isEmpty) {
      return 'Everything is already populated — nothing to add.';
    }
    if (log.isNotEmpty) {
      buffer.writeln('Added:');
      buffer.writeln(log.join('\n'));
    }
    if (errors.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln('Skipped (errors):');
      buffer.writeln(errors.join('\n'));
    }
    return buffer.toString().trim();
  }

  Future<void> _run(
    List<String> errors,
    String label,
    Future<void> Function() fn,
  ) async {
    try {
      await fn();
    } catch (e) {
      errors.add('• $label: $e');
    }
  }

  // ── Departments (stable doc ids so employees can reference them) ──
  Future<void> _seedDepartments(List<String> log) async {
    var upserted = 0;
    for (final name in DepartmentCatalog.names) {
      final id = DepartmentCatalog.docIdFor(name);
      final ref = _db.collection('departments').doc(id);
      final snap = await ref.get();
      await ref.set({
        'name': name,
        if (!snap.exists) 'createdAt': Timestamp.now(),
        'headCount': 0,
        'roleBreakdown': <String, int>{},
      }, SetOptions(merge: true));
      if (!snap.exists) upserted++;
    }
    if (upserted > 0) {
      log.add('• $upserted departments');
    }
  }

  // ── Employees (users) — always upsert so role + department stay in sync ──
  Future<List<SeededPerson>> _seedEmployees(List<String> log) async {
    final people = buildEmployeeSeed();
    var written = 0;
    WriteBatch? batch;
    var ops = 0;

    for (final p in people) {
      batch ??= _db.batch();
      final parts = p.name.split(' ');
      batch.set(_db.collection('users').doc(p.uid), {
        'email': p.email,
        'displayName': p.name,
        'firstName': parts.first,
        'lastName': parts.length > 1 ? parts.sublist(1).join(' ') : '',
        'photoUrl': null,
        'role': p.role,
        'permissions': <String>[],
        'department': p.department,
        'departmentId': p.departmentId,
        'designation': p.designation,
        'phoneNumber': p.phone,
        'createdAt': Timestamp.fromDate(p.joined),
        'isActive': true,
        'fcmToken': null,
      }, SetOptions(merge: true));
      written++;
      ops++;
      if (ops >= 400) {
        await batch.commit();
        batch = null;
        ops = 0;
      }
    }
    if (batch != null) await batch.commit();
    if (written > 0) log.add('• $written team members wired to departments');
    return people;
  }

  /// Writes manager, headcount and role breakdown onto each department doc.
  Future<void> _wireDepartmentsToRoster(
    List<SeededPerson> people,
    List<String> log,
  ) async {
    var wired = 0;
    for (final deptName in DepartmentCatalog.names) {
      final deptId = DepartmentCatalog.docIdFor(deptName);
      final members = people.where((p) => p.department == deptName).toList();
      if (members.isEmpty) continue;

      final roles = <String, int>{};
      for (final m in members) {
        roles[m.role] = (roles[m.role] ?? 0) + 1;
      }

      SeededPerson? manager;
      for (final m in members) {
        if (m.role == 'manager') {
          manager = m;
          break;
        }
      }
      manager ??= members.first;

      await _db.collection('departments').doc(deptId).set({
        'name': deptName,
        'managerId': manager.uid,
        'managerName': manager.name,
        'headCount': members.length,
        'roleBreakdown': roles,
      }, SetOptions(merge: true));
      wired++;
    }
    if (wired > 0) log.add('• $wired departments linked to managers & roles');
  }

  // ── Payroll ──
  Future<void> _seedPayslips(
    List<String> log,
    List<SeededPerson> people,
  ) async {
    if (!await _isEmpty('payslips')) return;
    final months = ['April 2026', 'May 2026', 'June 2026'];
    final batch = _db.batch();
    var count = 0;
    for (final p in people) {
      final base = p.baseSalary;
      for (var i = 0; i < months.length; i++) {
        final bonuses = (i == months.length - 1) ? base * 0.10 : base * 0.04;
        final deductions = base * 0.06;
        batch.set(_db.collection('payslips').doc(), {
          'userId': p.uid,
          'employeeName': p.name,
          'month': months[i],
          'generatedAt': Timestamp.fromDate(DateTime(2026, 4 + i, 28)),
          'baseSalary': base,
          'bonuses': bonuses,
          'deductions': deductions,
          'netPay': base + bonuses - deductions,
          'status': 'paid',
        });
        count++;
      }
    }
    await batch.commit();
    log.add('• $count payslips');
  }

  // ── Projects ──
  Future<void> _seedProjects(
    List<String> log,
    List<SeededPerson> people,
  ) async {
    if (!await _isEmpty('projects')) return;
    String name(int i) => people[i % people.length].name;
    final now = DateTime.now();
    final projects = <Map<String, dynamic>>[
      {
        'name': 'GIS Field Mapping Platform',
        'client': 'AgriTrack',
        'department': 'Engineering',
        'description':
            'Interactive maps, spatial dashboards and offline field tools for agricultural surveying teams.',
        'status': 'active',
        'priority': 'high',
        'progress': 62,
        'lead': name(2),
        'team': [name(0), name(1), name(3)],
        'tags': ['GIS', 'Flutter', 'Node'],
        'budget': 4500000,
        'startDate': Timestamp.fromDate(now.subtract(const Duration(days: 70))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 24))),
      },
      {
        'name': 'AI Operations Command Center',
        'client': 'Internal R&D',
        'department': 'Engineering',
        'description':
            'Premium AI dashboard for workflow automation, smart reporting and internal tooling.',
        'status': 'active',
        'priority': 'high',
        'progress': 45,
        'lead': name(4),
        'team': [name(0), name(5), name(9)],
        'tags': ['AI', 'React', 'Python'],
        'budget': 3200000,
        'startDate': Timestamp.fromDate(now.subtract(const Duration(days: 40))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 50))),
      },
      {
        'name': 'Client Portal Experience',
        'client': 'NorthBridge',
        'department': 'Product',
        'description':
            'Secure login, role-based reports and a clean SaaS-style dashboard experience.',
        'status': 'active',
        'priority': 'medium',
        'progress': 78,
        'lead': name(2),
        'team': [name(9), name(1)],
        'tags': ['SaaS', 'React'],
        'budget': 2100000,
        'startDate': Timestamp.fromDate(now.subtract(const Duration(days: 90))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 8))),
      },
      {
        'name': 'Service Booking App',
        'client': 'QuickServe',
        'department': 'Engineering',
        'description':
            'Mobile-first booking flow with notifications, customer actions and team scheduling.',
        'status': 'planning',
        'priority': 'medium',
        'progress': 12,
        'lead': name(4),
        'team': [name(1), name(5)],
        'tags': ['Mobile', 'Flutter'],
        'budget': 1800000,
        'startDate': Timestamp.fromDate(now.add(const Duration(days: 7))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 90))),
      },
      {
        'name': 'Cloud Migration & DevOps',
        'client': 'FinEdge',
        'department': 'Cloud & DevOps',
        'description':
            'Scalable cloud setup, CI/CD pipelines, performance tuning and secure hosting.',
        'status': 'active',
        'priority': 'high',
        'progress': 55,
        'lead': name(3),
        'team': [name(3), name(0)],
        'tags': ['Cloud', 'DevOps', 'AWS'],
        'budget': 2750000,
        'startDate': Timestamp.fromDate(now.subtract(const Duration(days: 30))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 35))),
      },
      {
        'name': 'Analytics Intelligence Layer',
        'client': 'Internal R&D',
        'department': 'Product',
        'description':
            'Data dashboards, automated insights and decision support for growing teams.',
        'status': 'onHold',
        'priority': 'low',
        'progress': 30,
        'lead': name(4),
        'team': [name(5), name(9)],
        'tags': ['Analytics', 'BI'],
        'budget': 1200000,
        'startDate': Timestamp.fromDate(now.subtract(const Duration(days: 55))),
        'dueDate': Timestamp.fromDate(now.add(const Duration(days: 60))),
      },
      {
        'name': 'E-commerce Replatform',
        'client': 'Bazaar',
        'department': 'Engineering',
        'description':
            'Headless commerce build with a fast storefront, CMS and payment integrations.',
        'status': 'completed',
        'priority': 'medium',
        'progress': 100,
        'lead': name(2),
        'team': [name(1), name(9), name(0)],
        'tags': ['E-commerce', 'Next.js'],
        'budget': 3600000,
        'startDate': Timestamp.fromDate(
          now.subtract(const Duration(days: 160)),
        ),
        'dueDate': Timestamp.fromDate(now.subtract(const Duration(days: 10))),
      },
      {
        'name': 'Marketing Site Revamp',
        'client': 'Internal',
        'department': 'Marketing',
        'description':
            'A premium marketing site refresh with new brand system and CMS-driven content.',
        'status': 'completed',
        'priority': 'low',
        'progress': 100,
        'lead': name(6),
        'team': [name(6), name(9)],
        'tags': ['Web', 'Brand'],
        'budget': 700000,
        'startDate': Timestamp.fromDate(
          now.subtract(const Duration(days: 120)),
        ),
        'dueDate': Timestamp.fromDate(now.subtract(const Duration(days: 30))),
      },
    ];
    final batch = _db.batch();
    for (final p in projects) {
      batch.set(_db.collection('projects').doc(), {
        ...p,
        'createdAt': Timestamp.now(),
      });
    }
    await batch.commit();
    log.add('• ${projects.length} projects');
  }

  // ── Pulse (recognition) ──
  Future<void> _seedPulse(
    List<String> log,
    List<SeededPerson> people,
    String currentName,
  ) async {
    if (!await _isEmpty('pulse')) return;
    String n(int i) => people[i % people.length].name;
    final entries = <Map<String, dynamic>>[
      {
        'fromName': currentName,
        'toName': n(0),
        'value': 'Excellence',
        'message':
            'Shipped the GIS mapping milestone two days early without dropping quality. Incredible work!',
      },
      {
        'fromName': n(2),
        'toName': n(1),
        'value': 'Ownership',
        'message':
            'Took full ownership of the client portal bug bash. A real safety net for the team.',
      },
      {
        'fromName': n(4),
        'toName': n(3),
        'value': 'Innovation',
        'message':
            'The new CI/CD pipeline cut our deploy time in half. Game changer.',
      },
      {
        'fromName': n(0),
        'toName': n(5),
        'value': 'Teamwork',
        'message': 'Jumped in to help QA over the weekend. Truly one team.',
      },
      {
        'fromName': n(6),
        'toName': n(9),
        'value': 'Customer First',
        'message':
            'Reworked the onboarding flow based on user feedback. Customers love it.',
      },
      {
        'fromName': n(3),
        'toName': n(4),
        'value': 'Excellence',
        'message':
            'Clear roadmap, crisp priorities. Made this sprint our smoothest yet.',
      },
    ];
    final batch = _db.batch();
    for (var i = 0; i < entries.length; i++) {
      batch.set(_db.collection('pulse').doc(), {
        ...entries[i],
        'fromId': '',
        'likedBy': <String>[],
        'createdAt': Timestamp.fromDate(
          DateTime.now().subtract(Duration(hours: i * 9 + 2)),
        ),
      });
    }
    await batch.commit();
    log.add('• ${entries.length} recognitions');
  }

  // ── Performance ──
  Future<void> _seedPerformance(
    List<String> log,
    List<SeededPerson> people,
  ) async {
    if (!await _isEmpty('performance')) return;
    final reviews = <Map<String, dynamic>>[
      {
        'employeeName': people[0].name,
        'reviewerName': people[2].name,
        'period': 'Q2 2026',
        'status': 'completed',
        'rating': 4.6,
        'goals': [
          {'title': 'Lead GIS platform delivery', 'progress': 80},
          {'title': 'Mentor two junior engineers', 'progress': 70},
        ],
        'strengths': 'Strong technical leadership and dependable delivery.',
        'focus': 'Delegate more to grow the team.',
      },
      {
        'employeeName': people[1].name,
        'reviewerName': people[2].name,
        'period': 'Q2 2026',
        'status': 'inProgress',
        'rating': 4.0,
        'goals': [
          {'title': 'Reduce portal defect rate', 'progress': 60},
          {'title': 'Improve test coverage to 80%', 'progress': 55},
        ],
        'strengths': 'Detail-oriented and consistent.',
        'focus': 'Communicate blockers earlier.',
      },
      {
        'employeeName': people[3].name,
        'reviewerName': people[4].name,
        'period': 'Q2 2026',
        'status': 'completed',
        'rating': 4.8,
        'goals': [
          {'title': 'Automate deployments', 'progress': 95},
          {'title': 'Cut cloud cost by 15%', 'progress': 75},
        ],
        'strengths': 'Exceptional automation mindset.',
        'focus': 'Document runbooks for the team.',
      },
      {
        'employeeName': people[5].name,
        'reviewerName': people[2].name,
        'period': 'Q2 2026',
        'status': 'inProgress',
        'rating': 3.8,
        'goals': [
          {'title': 'Own regression suite', 'progress': 50},
        ],
        'strengths': 'Thorough and reliable.',
        'focus': 'Adopt automated testing tools.',
      },
      {
        'employeeName': people[9].name,
        'reviewerName': people[2].name,
        'period': 'Q2 2026',
        'status': 'draft',
        'rating': 0,
        'goals': [
          {'title': 'Ship design system v2', 'progress': 40},
        ],
        'strengths': '',
        'focus': '',
      },
    ];
    final batch = _db.batch();
    for (final r in reviews) {
      batch.set(_db.collection('performance').doc(), {
        ...r,
        'createdAt': Timestamp.now(),
      });
    }
    await batch.commit();
    log.add('• ${reviews.length} performance reviews');
  }

  // ── Recruitment (jobs + applicants) ──
  Future<void> _seedRecruitment(List<String> log) async {
    if (await _isEmpty('jobs')) {
      final jobs = <Map<String, dynamic>>[
        {
          'title': 'Senior Flutter Engineer',
          'department': 'Engineering',
          'location': 'Lahore (Hybrid)',
          'type': 'Full-time',
          'status': 'open',
          'openings': 2,
          'description':
              'Build premium cross-platform apps with clean architecture and delightful UX.',
        },
        {
          'title': 'Cloud / DevOps Engineer',
          'department': 'Cloud & DevOps',
          'location': 'Remote',
          'type': 'Full-time',
          'status': 'open',
          'openings': 1,
          'description':
              'Own CI/CD, infrastructure-as-code and scalable, secure cloud deployments.',
        },
        {
          'title': 'Product Designer',
          'department': 'Design',
          'location': 'Lahore',
          'type': 'Full-time',
          'status': 'open',
          'openings': 1,
          'description':
              'Research-led design and Figma systems for premium digital products.',
        },
        {
          'title': 'AI/ML Engineer',
          'department': 'Engineering',
          'location': 'Remote',
          'type': 'Contract',
          'status': 'open',
          'openings': 1,
          'description':
              'Design and ship AI features: assistants, automation and smart search.',
        },
        {
          'title': 'Frontend Engineer (Intern)',
          'department': 'Engineering',
          'location': 'Lahore',
          'type': 'Internship',
          'status': 'closed',
          'openings': 1,
          'description':
              'Work alongside senior engineers building pixel-perfect React UIs.',
        },
      ];
      final batch = _db.batch();
      for (var i = 0; i < jobs.length; i++) {
        batch.set(_db.collection('jobs').doc(), {
          ...jobs[i],
          'postedAt': Timestamp.fromDate(
            DateTime.now().subtract(Duration(days: i * 5 + 2)),
          ),
        });
      }
      await batch.commit();
      log.add('• ${jobs.length} job openings');
    }

    if (await _isEmpty('applicants')) {
      final applicants = <List<Object>>[
        ['Ali Hassan', 'Senior Flutter Engineer', 'Interview', 4],
        ['Fatima Noor', 'Senior Flutter Engineer', 'Screening', 3],
        ['Daniyal Khan', 'Cloud / DevOps Engineer', 'Offer', 5],
        ['Sara Ahmed', 'Product Designer', 'Interview', 4],
        ['Omar Farooq', 'AI/ML Engineer', 'Applied', 0],
        ['Areeba Javed', 'Product Designer', 'Applied', 0],
        ['Hassan Raza', 'Cloud / DevOps Engineer', 'Hired', 5],
        ['Mehwish Ali', 'Senior Flutter Engineer', 'Rejected', 2],
        ['Bilal Sheikh', 'AI/ML Engineer', 'Screening', 3],
        ['Komal Riaz', 'Senior Flutter Engineer', 'Applied', 0],
      ];
      final batch = _db.batch();
      for (var i = 0; i < applicants.length; i++) {
        final a = applicants[i];
        final name = a[0] as String;
        batch.set(_db.collection('applicants').doc(), {
          'name': name,
          'jobTitle': a[1],
          'stage': a[2],
          'rating': a[3],
          'email': '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
          'appliedAt': Timestamp.fromDate(
            DateTime.now().subtract(Duration(days: i * 2 + 1)),
          ),
        });
      }
      await batch.commit();
      log.add('• ${applicants.length} candidates');
    }
  }

  // ── Gigs ──
  Future<void> _seedGigs(
    List<String> log,
    String currentUid,
    String currentName,
  ) async {
    if (!await _isEmpty('gigs')) return;
    final gigs = <Map<String, dynamic>>[
      {
        'title': 'Design a brand deck for a client pitch',
        'description':
            'Need a sharp 10-slide deck for an upcoming client pitch. Great for a designer who loves storytelling.',
        'status': 'open',
      },
      {
        'title': 'Write API docs for the GIS platform',
        'description':
            'Document the new GIS REST endpoints with examples. Perfect side gig for a technical writer.',
        'status': 'open',
      },
      {
        'title': 'Record a 2-min product demo video',
        'description':
            'Looking for someone to script and record a short demo of the AI command center.',
        'status': 'inProgress',
      },
      {
        'title': 'Run a Flutter lunch-and-learn',
        'description':
            'Host a 45-min internal session on Flutter performance best practices.',
        'status': 'open',
      },
    ];
    final batch = _db.batch();
    for (var i = 0; i < gigs.length; i++) {
      batch.set(_db.collection('gigs').doc(), {
        ...gigs[i],
        'ownerId': currentUid,
        'ownerName': currentName,
        'applicants': <String>[],
        'createdAt': Timestamp.fromDate(
          DateTime.now().subtract(Duration(days: i + 1)),
        ),
      });
    }
    await batch.commit();
    log.add('• ${gigs.length} internal gigs');
  }

  // ── Announcements ──
  Future<void> _seedAnnouncements(List<String> log, String authorName) async {
    if (!await _isEmpty('announcements')) return;
    final items = <Map<String, dynamic>>[
      {
        'title': 'Welcome to NEXUS HRMS',
        'content':
            'Our new people platform is live. Track attendance, leave, payslips, projects and recognition — all in one place.',
      },
      {
        'title': 'Q3 All-Hands — 30 June',
        'content':
            'Join the company all-hands on 30 June at 4 PM. We will share the roadmap, new wins and celebrate our teams.',
      },
      {
        'title': 'New Health Insurance Partner',
        'content':
            'We have upgraded our health coverage. Updated cards and policy details will reach your inbox this week.',
      },
      {
        'title': 'Referral Bonus Increased',
        'content':
            'Refer a great engineer or designer and earn an increased referral bonus. Check the open roles in Recruitment.',
      },
    ];
    final batch = _db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.set(_db.collection('announcements').doc(), {
        ...items[i],
        'audience': 'all',
        'department': null,
        'published': true,
        'authorName': authorName,
        'readBy': <String>[],
        'createdAt': Timestamp.fromDate(
          DateTime.now().subtract(Duration(days: i, hours: i * 3)),
        ),
      });
    }
    await batch.commit();
    log.add('• ${items.length} announcements');
  }

  // ── Holidays ──
  Future<void> _seedHolidays(List<String> log) async {
    if (!await _isEmpty('holidays')) return;
    final items = <Map<String, dynamic>>[
      {'name': 'Eid ul-Adha', 'date': DateTime(2026, 5, 27)},
      {'name': 'Independence Day', 'date': DateTime(2026, 8, 14)},
      {'name': 'Iqbal Day', 'date': DateTime(2026, 11, 9)},
      {'name': 'Quaid-e-Azam Day', 'date': DateTime(2026, 12, 25)},
    ];
    final batch = _db.batch();
    for (final h in items) {
      batch.set(_db.collection('holidays').doc(), {
        'name': h['name'],
        'date': Timestamp.fromDate(h['date'] as DateTime),
      });
    }
    await batch.commit();
    log.add('• ${items.length} holidays');
  }

  // ── Notices ──
  Future<void> _seedNotices(List<String> log) async {
    if (!await _isEmpty('notices')) return;
    final items = <Map<String, dynamic>>[
      {
        'title': 'Office timings during summer',
        'description':
            'From July, office hours shift to 9 AM – 5 PM. Remote-friendly Fridays continue.',
      },
      {
        'title': 'Laptop refresh program',
        'description':
            'Eligible team members can request a hardware upgrade through People Ops this quarter.',
      },
      {
        'title': 'Security training due',
        'description':
            'Please complete the annual security awareness module by month end.',
      },
    ];
    final batch = _db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.set(_db.collection('notices').doc(), {
        ...items[i],
        'date': Timestamp.fromDate(
          DateTime.now().subtract(Duration(days: i * 2)),
        ),
      });
    }
    await batch.commit();
    log.add('• ${items.length} notices');
  }

  // ── Notifications (for the current user) ──
  Future<void> _seedNotifications(List<String> log, String uid) async {
    if (uid.isEmpty) return;
    final existing = await _db
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return;
    final items = <Map<String, dynamic>>[
      {
        'title': 'Payslip available',
        'body': 'Your June 2026 payslip has been generated.',
        'type': 'payroll',
      },
      {
        'title': 'New recognition',
        'body': 'You received kudos for Excellence. Open Pulse to see it.',
        'type': 'pulse',
      },
      {
        'title': 'All-hands reminder',
        'body': 'Company all-hands starts at 4 PM on 30 June.',
        'type': 'announcement',
      },
      {
        'title': 'Project update',
        'body': 'Client Portal Experience moved to 78% complete.',
        'type': 'project',
      },
    ];
    final batch = _db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.set(_db.collection('notifications').doc(), {
        ...items[i],
        'userId': uid,
        'read': i > 1,
        'createdAt': Timestamp.fromDate(
          DateTime.now().subtract(Duration(hours: i * 6 + 1)),
        ),
      });
    }
    await batch.commit();
    log.add('• ${items.length} notifications');
  }
}
