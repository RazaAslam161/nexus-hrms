import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/rbac/rbac.dart';
import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/department/presentation/pages/department_page.dart';
import '../../features/employee/presentation/pages/employee_list_page.dart';
import '../../features/employee/presentation/pages/employee_management_page.dart';
import '../../features/leave/presentation/pages/leave_page.dart';
import '../../features/payroll/presentation/pages/admin_payroll_page.dart';
import '../../features/payroll/presentation/pages/employee_payslips_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../shared/widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Deep-linkable standalone module routes that must be guarded by RBAC, mapped
/// to their nav-catalog slug. A signed-in user who cannot access the slug is
/// redirected home rather than landing on an admin screen they can't use.
const Map<String, String> _guardedSlugForRoute = {
  '/employees': 'employees',
  '/employee-list': 'employees',
  '/departments': 'departments',
  '/attendance': 'attendance',
  '/leave': 'leave',
  '/payroll': 'payroll',
};

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuth = authState is AuthAuthenticated;
      final user = authState is AuthAuthenticated ? authState.user : null;
      final location = state.matchedLocation;
      final isSplash = location == '/splash';
      final isAuthRoute =
          location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';

      if (isSplash) return null;
      if (!isAuth && !isAuthRoute) return '/login';
      if (isAuth && isAuthRoute) return '/';

      // Role/permission guard for deep-linkable module routes.
      if (user != null) {
        final slug = _guardedSlugForRoute[location];
        if (slug != null &&
            !canAccessSlug(user.appRole, user.effectivePerms, slug)) {
          return '/';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),

      // ── Auth (no shell) ──
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // ── Authenticated home: role-aware shell ──
      GoRoute(path: '/', builder: (context, state) => const MainShell()),

      // ── Full-screen module routes (opened from dashboard quick actions) ──
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/attendance',
        builder: (context, state) => const AttendancePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/leave',
        builder: (context, state) => const LeavePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/employee-list',
        builder: (context, state) => const EmployeeListPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/employees',
        builder: (context, state) => const EmployeeManagementPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/departments',
        builder: (context, state) => const DepartmentPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/payroll',
        builder: (context, state) {
          // Render the role-appropriate payroll screen (the in-shell route does
          // the same): admins manage payroll, employees see their own payslips.
          final auth = ref.read(authControllerProvider);
          final user = auth is AuthAuthenticated ? auth.user : null;
          return (user?.isPrivileged ?? false)
              ? const AdminPayrollPage()
              : const EmployeePayslipsPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
    ],
  );
});
