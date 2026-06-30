import 'package:advanced_hrms_mobile/core/rbac/rbac.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appRoleFromString', () {
    test('maps known roles', () {
      expect(appRoleFromString('superAdmin'), AppRole.superAdmin);
      expect(appRoleFromString('admin'), AppRole.admin);
      expect(appRoleFromString('manager'), AppRole.manager);
      expect(appRoleFromString('recruiter'), AppRole.recruiter);
      expect(appRoleFromString('employee'), AppRole.employee);
    });

    test('defaults unknown/null to employee', () {
      expect(appRoleFromString(null), AppRole.employee);
      expect(appRoleFromString('nonsense'), AppRole.employee);
    });
  });

  group('effectivePermissions', () {
    test('falls back to role defaults when no explicit perms', () {
      final perms = effectivePermissions(AppRole.employee, const []);
      expect(perms, contains('leave.apply'));
      expect(perms, contains('payroll.read'));
      expect(perms, isNot(contains('employees.create')));
    });

    test('explicit perms win as-is (Super Admin can scope precisely)', () {
      final perms = effectivePermissions(AppRole.admin, const ['only.this']);
      expect(perms, equals({'only.this'}));
    });

    test('superAdmin defaults to every permission', () {
      final perms = effectivePermissions(AppRole.superAdmin, const []);
      expect(perms, containsAll(allPermissions));
    });
  });

  group('canAccessSlug', () {
    final employeePerms = effectivePermissions(AppRole.employee, const []);
    final adminPerms = effectivePermissions(AppRole.admin, const []);

    test('dashboard and settings are always accessible', () {
      expect(canAccessSlug(AppRole.employee, employeePerms, ''), isTrue);
      expect(
        canAccessSlug(AppRole.employee, employeePerms, 'settings'),
        isTrue,
      );
    });

    test('employee cannot reach admin-only modules', () {
      expect(
        canAccessSlug(AppRole.employee, employeePerms, 'employees'),
        isFalse,
      );
      expect(
        canAccessSlug(AppRole.employee, employeePerms, 'departments'),
        isFalse,
      );
      expect(
        canAccessSlug(AppRole.employee, employeePerms, 'analytics'),
        isFalse,
      );
      expect(canAccessSlug(AppRole.employee, employeePerms, 'access'), isFalse);
    });

    test('employee can reach their own modules', () {
      expect(canAccessSlug(AppRole.employee, employeePerms, 'payroll'), isTrue);
      expect(canAccessSlug(AppRole.employee, employeePerms, 'leave'), isTrue);
      expect(
        canAccessSlug(AppRole.employee, employeePerms, 'attendance'),
        isTrue,
      );
    });

    test('admin can reach employees and departments', () {
      expect(canAccessSlug(AppRole.admin, adminPerms, 'employees'), isTrue);
      expect(canAccessSlug(AppRole.admin, adminPerms, 'departments'), isTrue);
    });
  });

  group('navItemsForUser', () {
    test('employee nav excludes admin destinations', () {
      final perms = effectivePermissions(AppRole.employee, const []);
      final slugs = navItemsForUser(
        AppRole.employee,
        perms,
      ).map((d) => d.slug).toSet();
      expect(slugs, contains('leave'));
      expect(slugs, contains('payroll'));
      expect(slugs, isNot(contains('employees')));
      expect(slugs, isNot(contains('analytics')));
    });

    test('manager sees My Team but not Access', () {
      final perms = effectivePermissions(AppRole.manager, const []);
      final slugs = navItemsForUser(
        AppRole.manager,
        perms,
      ).map((d) => d.slug).toSet();
      expect(slugs, contains('employees')); // "My Team"
      expect(slugs, isNot(contains('access')));
    });

    test('recruiter sees recruitment but not payroll', () {
      final perms = effectivePermissions(AppRole.recruiter, const []);
      final slugs = navItemsForUser(
        AppRole.recruiter,
        perms,
      ).map((d) => d.slug).toSet();
      expect(slugs, contains('recruitment'));
      expect(slugs, isNot(contains('payroll')));
    });
  });

  group('role display metadata', () {
    test('every role exposes non-empty labels and a key', () {
      for (final role in AppRole.values) {
        expect(role.key, isNotEmpty);
        expect(role.portalLabel, isNotEmpty);
        expect(role.portalDescription, isNotEmpty);
        expect(role.shortLabel, isNotEmpty);
        expect(role.defaultDesignation, isNotEmpty);
      }
    });
  });

  group('NavDestination.route', () {
    test('maps empty slug to / and others to /slug', () {
      expect(navCatalog.firstWhere((d) => d.slug == '').route, '/');
      expect(navCatalog.firstWhere((d) => d.slug == 'leave').route, '/leave');
    });
  });
}
