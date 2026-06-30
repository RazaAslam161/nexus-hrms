import '../constants/department_catalog.dart';

/// Demo employee roster used by [SeedService].
class SeededPerson {
  final String uid;
  final String name;
  final String department;
  final String departmentId;
  final String designation;
  final String role;
  final String email;
  final String phone;
  final double baseSalary;
  final DateTime joined;

  const SeededPerson({
    required this.uid,
    required this.name,
    required this.department,
    required this.departmentId,
    required this.designation,
    this.role = 'employee',
    required this.email,
    required this.phone,
    this.baseSalary = 240000,
    required this.joined,
  });
}

/// Builds a roster of 55 employees spread across every department with varied
/// roles (managers, admins, recruiters, and individual contributors).
List<SeededPerson> buildEmployeeSeed() {
  const firstNames = [
    'Ayesha',
    'Bilal',
    'Hina',
    'Usman',
    'Sana',
    'Fahad',
    'Mariam',
    'Zain',
    'Nida',
    'Hamza',
    'Iqra',
    'Omar',
    'Fatima',
    'Ali',
    'Sara',
    'Hassan',
    'Amna',
    'Tariq',
    'Rabia',
    'Kamran',
    'Laiba',
    'Saad',
    'Mahnoor',
    'Waqas',
    'Anaya',
    'Imran',
    'Hira',
    'Danish',
    'Mehwish',
    'Arslan',
    'Sadia',
    'Farhan',
    'Kiran',
    'Shahzaib',
    'Areeba',
    'Rashid',
    'Nimra',
    'Adnan',
    'Sana',
    'Yasir',
    'Huma',
    'Faisal',
    'Zoya',
    'Babar',
    'Eman',
    'Salman',
    'Alina',
    'Junaid',
    'Maha',
    'Asad',
    'Noor',
    'Rehan',
    'Palwasha',
    'Ahmed',
    'Saima',
  ];
  const lastNames = [
    'Khan',
    'Ahmed',
    'Raza',
    'Tariq',
    'Malik',
    'Sheikh',
    'Yousaf',
    'Abbas',
    'Aslam',
    'Iqbal',
    'Saeed',
    'Hussain',
    'Ali',
    'Siddiqui',
    'Chaudhry',
    'Mirza',
    'Butt',
    'Qureshi',
    'Hashmi',
    'Javed',
    'Akram',
    'Nawaz',
    'Rashid',
    'Baig',
    'Shah',
    'Ansari',
    'Mahmood',
    'Haider',
    'Zafar',
  ];

  var nameIdx = 0;
  String nextName() {
    final f = firstNames[nameIdx % firstNames.length];
    // 13 is coprime with the 29 surnames, so each consecutive employee gets a
    // different surname (no more "everyone is a Khan").
    final l = lastNames[(nameIdx * 13) % lastNames.length];
    nameIdx++;
    return '$f $l';
  }

  String slug(String name) =>
      name.toLowerCase().replaceAll(' ', '.').replaceAll("'", '');

  var empNo = 1;
  SeededPerson add({
    required String department,
    required String designation,
    String role = 'employee',
    double baseSalary = 240000,
    int joinMonth = 3,
    int joinYear = 2024,
  }) {
    final name = nextName();
    final uid = 'seed_emp_${empNo.toString().padLeft(2, '0')}';
    empNo++;
    return SeededPerson(
      uid: uid,
      name: name,
      department: department,
      departmentId: DepartmentCatalog.docIdFor(department),
      designation: designation,
      role: role,
      email: '${slug(name)}@metalabstech.com',
      phone:
          '+92 3${(empNo + 10).toString().padLeft(2, '0')} ${(1000000 + empNo * 137).toString().substring(0, 7)}',
      baseSalary: baseSalary,
      joined: DateTime(joinYear, joinMonth, 1 + (empNo % 28)),
    );
  }

  final roster = <SeededPerson>[];

  // ── Engineering (10) ──
  roster.add(
    add(
      department: 'Engineering',
      designation: 'Engineering Manager',
      role: 'manager',
      baseSalary: 420000,
    ),
  );
  for (final title in [
    'Senior Software Engineer',
    'Software Engineer',
    'Frontend Engineer',
    'Backend Engineer',
    'Mobile Developer',
    'Full Stack Engineer',
    'DevSecOps Engineer',
    'Platform Engineer',
    'QA Automation Engineer',
  ]) {
    roster.add(
      add(
        department: 'Engineering',
        designation: title,
        baseSalary: title.contains('Senior') ? 320000 : 260000,
      ),
    );
  }

  // ── Design (6) ──
  roster.add(
    add(
      department: 'Design',
      designation: 'Design Lead',
      role: 'manager',
      baseSalary: 380000,
    ),
  );
  for (final title in [
    'Senior UI/UX Designer',
    'Product Designer',
    'Visual Designer',
    'UX Researcher',
    'Motion Designer',
  ]) {
    roster.add(
      add(department: 'Design', designation: title, baseSalary: 280000),
    );
  }

  // ── Product (6) ──
  roster.add(
    add(
      department: 'Product',
      designation: 'Product Manager',
      role: 'manager',
      baseSalary: 400000,
    ),
  );
  for (final title in [
    'Associate Product Manager',
    'Product Analyst',
    'Business Analyst',
    'Product Owner',
    'Scrum Master',
  ]) {
    roster.add(
      add(department: 'Product', designation: title, baseSalary: 300000),
    );
  }

  // ── Cloud & DevOps (7) ──
  roster.add(
    add(
      department: 'Cloud & DevOps',
      designation: 'DevOps Lead',
      role: 'manager',
      baseSalary: 390000,
    ),
  );
  for (final title in [
    'DevOps Engineer',
    'Cloud Architect',
    'Site Reliability Engineer',
    'Infrastructure Engineer',
    'Kubernetes Specialist',
    'Cloud Security Engineer',
  ]) {
    roster.add(
      add(department: 'Cloud & DevOps', designation: title, baseSalary: 340000),
    );
  }

  // ── Quality Assurance (6) ──
  roster.add(
    add(
      department: 'Quality Assurance',
      designation: 'QA Lead',
      role: 'manager',
      baseSalary: 360000,
    ),
  );
  for (final title in [
    'Senior QA Engineer',
    'QA Engineer',
    'Test Automation Engineer',
    'Manual Tester',
    'Performance Tester',
  ]) {
    roster.add(
      add(
        department: 'Quality Assurance',
        designation: title,
        baseSalary: 250000,
      ),
    );
  }

  // ── Marketing (6) ──
  roster.add(
    add(
      department: 'Marketing',
      designation: 'Marketing Manager',
      role: 'manager',
      baseSalary: 350000,
    ),
  );
  for (final title in [
    'Digital Marketing Specialist',
    'Content Strategist',
    'SEO Analyst',
    'Social Media Manager',
    'Brand Coordinator',
  ]) {
    roster.add(
      add(department: 'Marketing', designation: title, baseSalary: 270000),
    );
  }

  // ── Sales (6) ──
  roster.add(
    add(
      department: 'Sales',
      designation: 'Sales Manager',
      role: 'manager',
      baseSalary: 370000,
    ),
  );
  for (final title in [
    'Account Executive',
    'Business Development Rep',
    'Sales Engineer',
    'Key Account Manager',
    'Inside Sales Rep',
  ]) {
    roster.add(
      add(department: 'Sales', designation: title, baseSalary: 290000),
    );
  }

  // ── People Ops (8) — admin, recruiter, manager, then ICs ──
  roster.add(
    add(
      department: 'People Ops',
      designation: 'HR Administrator',
      role: 'admin',
      baseSalary: 360000,
    ),
  );
  roster.add(
    add(
      department: 'People Ops',
      designation: 'Technical Recruiter',
      role: 'recruiter',
      baseSalary: 300000,
    ),
  );
  roster.add(
    add(
      department: 'People Ops',
      designation: 'HR Manager',
      role: 'manager',
      baseSalary: 380000,
    ),
  );
  for (final title in [
    'HR Business Partner',
    'People Operations Specialist',
    'Payroll Coordinator',
    'Learning & Development Officer',
    'Employee Relations Specialist',
  ]) {
    roster.add(
      add(department: 'People Ops', designation: title, baseSalary: 280000),
    );
  }

  assert(roster.length >= 50, 'Expected at least 50 seeded employees');
  return roster;
}
