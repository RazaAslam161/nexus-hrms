import 'package:flutter/material.dart';

/// Role-based access control, mirrored 1:1 from the web app
/// (`backend/src/common/constants/permissions.ts`, `roles.ts` and
/// `backend/src/modules/auth/service.ts` `roleDefaults`, plus the frontend
/// `lib/constants.ts` portal + nav catalog).
///
/// The mobile app keeps the same five role portals, the same permission
/// catalog, and the same permission-gated navigation — only the data layer
/// differs (Firestore instead of the Node API).

// ─────────────────────────────────────────────────────────────
// Roles
// ─────────────────────────────────────────────────────────────

enum AppRole { superAdmin, admin, manager, employee, recruiter }

AppRole appRoleFromString(String? value) {
  switch (value) {
    case 'superAdmin':
      return AppRole.superAdmin;
    case 'admin':
      return AppRole.admin;
    case 'manager':
      return AppRole.manager;
    case 'recruiter':
      return AppRole.recruiter;
    case 'employee':
    default:
      return AppRole.employee;
  }
}

extension AppRoleX on AppRole {
  String get key {
    switch (this) {
      case AppRole.superAdmin:
        return 'superAdmin';
      case AppRole.admin:
        return 'admin';
      case AppRole.manager:
        return 'manager';
      case AppRole.employee:
        return 'employee';
      case AppRole.recruiter:
        return 'recruiter';
    }
  }

  /// Portal label shown in the navbar / nav drawer (mirrors portalConfigByRole).
  String get portalLabel {
    switch (this) {
      case AppRole.superAdmin:
        return 'Super Admin Portal';
      case AppRole.admin:
        return 'HR Portal';
      case AppRole.manager:
        return 'Manager Portal';
      case AppRole.employee:
        return 'Employee Self-Service';
      case AppRole.recruiter:
        return 'Recruiter Portal';
    }
  }

  String get portalDescription {
    switch (this) {
      case AppRole.superAdmin:
        return 'Global system control, platform governance, and cross-office oversight.';
      case AppRole.admin:
        return 'People operations, payroll approvals, recruitment, and policy execution.';
      case AppRole.manager:
        return 'Team approvals, attendance visibility, and performance follow-through.';
      case AppRole.employee:
        return 'Personal attendance, leave, payslips, announcements, and recognition.';
      case AppRole.recruiter:
        return 'Careers publishing, ATS pipeline movement, and hiring coordination.';
    }
  }

  /// Short label used on chips / badges.
  String get shortLabel {
    switch (this) {
      case AppRole.superAdmin:
        return 'Super Admin';
      case AppRole.admin:
        return 'HR Admin';
      case AppRole.manager:
        return 'Manager';
      case AppRole.employee:
        return 'Employee';
      case AppRole.recruiter:
        return 'Recruiter';
    }
  }

  String get defaultDesignation {
    switch (this) {
      case AppRole.superAdmin:
        return 'Super Admin';
      case AppRole.admin:
        return 'HR Admin';
      case AppRole.manager:
        return 'Team Manager';
      case AppRole.employee:
        return 'Employee';
      case AppRole.recruiter:
        return 'Recruiter';
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Permission catalog (mirror of modulePermissions)
// ─────────────────────────────────────────────────────────────

const Map<String, List<String>> modulePermissions = {
  'auth': ['register', 'login', 'refresh', 'logout', 'mfa'],
  'employees': [
    'read',
    'create',
    'update',
    'delete',
    'import',
    'upload',
    'timeline',
  ],
  'departments': ['read', 'create', 'update', 'delete', 'orgchart'],
  'attendance': ['read', 'checkin', 'checkout', 'manage', 'approve'],
  'leave': ['read', 'apply', 'approve', 'manage'],
  'payroll': ['read', 'process', 'approve', 'export'],
  'performance': ['read', 'manage', 'feedback', 'review'],
  'recruitment': ['read', 'manage', 'public', 'pipeline'],
  'analytics': ['read', 'reports'],
  'notifications': ['read', 'manage'],
  'pulse': ['read', 'respond', 'manage'],
  'gigs': ['read', 'create', 'manage'],
  'announcements': ['read', 'publish', 'manage'],
  'projects': ['read', 'create', 'update', 'assign', 'status'],
};

List<String> get allPermissions => [
  for (final entry in modulePermissions.entries)
    for (final action in entry.value) '${entry.key}.$action',
];

/// Default permission sets per role (mirror of `roleDefaults` in service.ts).
final Map<AppRole, List<String>> roleDefaults = {
  AppRole.superAdmin: allPermissions,
  AppRole.admin: const [
    'auth.register',
    'employees.read',
    'employees.create',
    'employees.update',
    'employees.delete',
    'employees.import',
    'employees.upload',
    'departments.read',
    'departments.create',
    'departments.update',
    'departments.delete',
    'attendance.read',
    'attendance.checkin',
    'attendance.checkout',
    'attendance.manage',
    'leave.read',
    'leave.apply',
    'leave.approve',
    'leave.manage',
    'projects.read',
    'projects.create',
    'projects.update',
    'projects.assign',
    'projects.status',
    'payroll.read',
    'payroll.process',
    'payroll.approve',
    'payroll.export',
    'recruitment.read',
    'recruitment.manage',
    'analytics.read',
    'analytics.reports',
    'notifications.read',
    'announcements.publish',
    'announcements.manage',
    'pulse.manage',
    'gigs.read',
    'gigs.create',
    'gigs.manage',
    'performance.read',
    'performance.manage',
  ],
  AppRole.manager: const [
    'employees.read',
    'departments.read',
    'departments.orgchart',
    'attendance.read',
    'attendance.checkin',
    'attendance.checkout',
    'leave.read',
    'leave.apply',
    'leave.approve',
    'projects.read',
    'projects.create',
    'projects.update',
    'projects.assign',
    'projects.status',
    'payroll.read',
    'performance.read',
    'performance.review',
    'notifications.read',
    'announcements.read',
    'gigs.read',
    'gigs.create',
    'gigs.manage',
  ],
  AppRole.recruiter: const [
    'recruitment.read',
    'recruitment.manage',
    'recruitment.pipeline',
    'notifications.read',
    'announcements.read',
  ],
  AppRole.employee: const [
    'attendance.checkin',
    'attendance.checkout',
    'attendance.read',
    'leave.apply',
    'leave.read',
    'payroll.read',
    'projects.read',
    'projects.status',
    'notifications.read',
    'announcements.read',
    'pulse.read',
    'pulse.respond',
    'gigs.read',
  ],
};

/// Effective permissions for a user, mirroring the web's
/// `resolveRolePermissions`: if an explicit permission list is stored on the
/// account it wins as-is (so a Super Admin can grant/revoke precisely);
/// otherwise we fall back to the role defaults (admins set only the role in the
/// Firebase console, so we derive the rest).
Set<String> effectivePermissions(AppRole role, List<String> explicit) {
  if (explicit.isNotEmpty) return explicit.toSet();
  return {...(roleDefaults[role] ?? const [])};
}

// ─────────────────────────────────────────────────────────────
// Navigation catalog (mirror of navCatalog in constants.ts)
// ─────────────────────────────────────────────────────────────

class NavDestination {
  final String label;
  final String slug; // '' == dashboard
  final IconData icon;
  final List<AppRole> roles;
  final List<String> permissions;

  const NavDestination({
    required this.label,
    required this.slug,
    required this.icon,
    required this.roles,
    this.permissions = const [],
  });

  /// Mobile route path for this destination.
  String get route => slug.isEmpty ? '/' : '/$slug';
}

const List<NavDestination> navCatalog = [
  NavDestination(
    label: 'Dashboard',
    slug: '',
    icon: Icons.space_dashboard_rounded,
    roles: AppRole.values,
  ),
  NavDestination(
    label: 'Employees',
    slug: 'employees',
    icon: Icons.groups_rounded,
    roles: [AppRole.superAdmin, AppRole.admin],
    permissions: ['employees.read'],
  ),
  NavDestination(
    label: 'My Team',
    slug: 'employees',
    icon: Icons.groups_rounded,
    roles: [AppRole.manager],
    permissions: ['employees.read'],
  ),
  NavDestination(
    label: 'Departments',
    slug: 'departments',
    icon: Icons.apartment_rounded,
    roles: [AppRole.superAdmin, AppRole.admin],
    permissions: ['departments.read'],
  ),
  NavDestination(
    label: 'Attendance',
    slug: 'attendance',
    icon: Icons.fact_check_rounded,
    roles: [
      AppRole.superAdmin,
      AppRole.admin,
      AppRole.manager,
      AppRole.employee,
    ],
    permissions: ['attendance.read'],
  ),
  NavDestination(
    label: 'Leave',
    slug: 'leave',
    icon: Icons.event_available_rounded,
    roles: [
      AppRole.superAdmin,
      AppRole.admin,
      AppRole.manager,
      AppRole.employee,
    ],
    permissions: ['leave.read'],
  ),
  NavDestination(
    label: 'Projects',
    slug: 'projects',
    icon: Icons.view_kanban_rounded,
    roles: [AppRole.superAdmin, AppRole.manager, AppRole.employee],
    permissions: ['projects.read'],
  ),
  NavDestination(
    label: 'Payroll',
    slug: 'payroll',
    icon: Icons.payments_rounded,
    roles: [AppRole.superAdmin, AppRole.admin, AppRole.employee],
    permissions: ['payroll.read'],
  ),
  NavDestination(
    label: 'Performance',
    slug: 'performance',
    icon: Icons.trending_up_rounded,
    roles: [AppRole.superAdmin, AppRole.admin, AppRole.manager],
    permissions: ['performance.read'],
  ),
  NavDestination(
    label: 'Recruitment',
    slug: 'recruitment',
    icon: Icons.work_rounded,
    roles: [AppRole.superAdmin, AppRole.admin, AppRole.recruiter],
    permissions: ['recruitment.read'],
  ),
  NavDestination(
    label: 'Analytics',
    slug: 'analytics',
    icon: Icons.insights_rounded,
    roles: [AppRole.superAdmin, AppRole.admin],
    permissions: ['analytics.read'],
  ),
  NavDestination(
    label: 'Access',
    slug: 'access',
    icon: Icons.verified_user_rounded,
    roles: [AppRole.superAdmin],
    permissions: ['auth.register'],
  ),
  NavDestination(
    label: 'Pulse',
    slug: 'pulse',
    icon: Icons.auto_awesome_rounded,
    roles: [AppRole.superAdmin, AppRole.employee],
    permissions: ['pulse.read'],
  ),
  NavDestination(
    label: 'Gigs',
    slug: 'gigs',
    icon: Icons.bolt_rounded,
    roles: [AppRole.superAdmin, AppRole.manager, AppRole.employee],
    permissions: ['gigs.read'],
  ),
  NavDestination(
    label: 'Announcements',
    slug: 'announcements',
    icon: Icons.campaign_rounded,
    roles: [
      AppRole.superAdmin,
      AppRole.admin,
      AppRole.manager,
      AppRole.employee,
      AppRole.recruiter,
    ],
    permissions: ['announcements.read'],
  ),
  NavDestination(
    label: 'Notifications',
    slug: 'notifications',
    icon: Icons.notifications_rounded,
    roles: [
      AppRole.superAdmin,
      AppRole.admin,
      AppRole.manager,
      AppRole.employee,
      AppRole.recruiter,
    ],
    permissions: ['notifications.read'],
  ),
  NavDestination(
    label: 'Settings',
    slug: 'settings',
    icon: Icons.settings_rounded,
    roles: AppRole.values,
  ),
];

/// Visible nav destinations for a user, filtered by role + permissions.
List<NavDestination> navItemsForUser(AppRole role, Set<String> permissions) {
  return navCatalog
      .where((item) => item.roles.contains(role))
      .where((item) => item.permissions.every(permissions.contains))
      .toList();
}

/// Whether the user can open a given module slug.
bool canAccessSlug(AppRole role, Set<String> permissions, String slug) {
  if (slug.isEmpty) return true; // dashboard always available
  if (slug == 'settings') return true; // settings always available
  return navItemsForUser(role, permissions).any((i) => i.slug == slug);
}
