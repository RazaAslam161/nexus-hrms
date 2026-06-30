import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/rbac/rbac.dart';
import '../../core/theme/app_colors.dart';
import '../../features/access/presentation/pages/access_control_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/announcements/presentation/pages/announcements_page.dart';
import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
// Existing module pages
import '../../features/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/department/presentation/pages/department_page.dart';
import '../../features/employee/presentation/pages/employee_management_page.dart';
import '../../features/gigs/presentation/pages/gigs_page.dart';
import '../../features/leave/presentation/pages/leave_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/payroll/presentation/pages/admin_payroll_page.dart';
import '../../features/payroll/presentation/pages/employee_payslips_page.dart';
import '../../features/performance/presentation/pages/performance_page.dart';
// New modules (mirrored from the web app)
import '../../features/projects/presentation/pages/projects_page.dart';
import '../../features/pulse/presentation/pages/pulse_page.dart';
import '../../features/recruitment/presentation/pages/recruitment_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import 'app_bottom_nav.dart';

/// The authenticated home. Renders the correct module for the user's role and
/// permissions, with a permission-gated bottom bar + a "More" sheet for the
/// overflow destinations. This single shell replaces the old admin/employee
/// split and supports all five role portals.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  String _slug = '';

  static const int _barSlots = 4; // primary destinations before "More"

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final destinations = navItemsForUser(user.appRole, user.effectivePerms);

    // Make sure the active slug is valid for this role.
    if (!destinations.any((d) => d.slug == _slug)) {
      _slug = '';
    }

    final overflow = destinations.length > 5;
    final primary = overflow
        ? destinations.take(_barSlots).toList()
        : destinations;
    final rest = overflow
        ? destinations.skip(_barSlots).toList()
        : <NavDestination>[];

    final activeInBar = primary.indexWhere((d) => d.slug == _slug);
    final currentIndex = activeInBar >= 0
        ? activeInBar
        : primary.length; // "More" slot

    final items = <AppNavItem>[
      for (final d in primary)
        AppNavItem(
          icon: d.icon,
          label: d.label,
          onTap: () => setState(() => _slug = d.slug),
        ),
      if (overflow)
        AppNavItem(
          icon: Icons.more_horiz_rounded,
          label: 'More',
          onTap: () => _openMore(context, rest),
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _pageForSlug(_slug, user),
      bottomNavigationBar: AppBottomNav(
        items: items,
        currentIndex: currentIndex,
      ),
    );
  }

  void _openMore(BuildContext context, List<NavDestination> rest) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'More',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    for (final d in rest)
                      _MoreTile(
                        destination: d,
                        selected: d.slug == _slug,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _slug = d.slug);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pageForSlug(String slug, UserEntity user) {
    switch (slug) {
      case '':
        return user.isPrivileged
            ? const AdminDashboardPage()
            : const DashboardPage();
      case 'employees':
        return const EmployeeManagementPage();
      case 'departments':
        return const DepartmentPage();
      case 'attendance':
        return const AttendancePage();
      case 'leave':
        return const LeavePage();
      case 'projects':
        return const ProjectsPage();
      case 'payroll':
        return user.isPrivileged
            ? const AdminPayrollPage()
            : const EmployeePayslipsPage();
      case 'performance':
        return const PerformancePage();
      case 'recruitment':
        return const RecruitmentPage();
      case 'analytics':
        return const AnalyticsPage();
      case 'access':
        return const AccessControlPage();
      case 'pulse':
        return const PulsePage();
      case 'gigs':
        return const GigsPage();
      case 'announcements':
        return const AnnouncementsPage();
      case 'notifications':
        return const NotificationsPage();
      case 'settings':
        return const SettingsPage();
      default:
        return const DashboardPage();
    }
  }
}

class _MoreTile extends StatelessWidget {
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _MoreTile({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.16)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                destination.icon,
                color: selected ? AppColors.secondary : AppColors.textSecondary,
                size: 26,
              ),
              const SizedBox(height: 8),
              Text(
                destination.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
