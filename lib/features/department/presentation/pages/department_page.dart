import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/rbac/rbac.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../employee/presentation/providers/admin_employee_provider.dart';
import '../../domain/department_members.dart';
import '../providers/department_provider.dart';
import '../widgets/department_form_dialog.dart';
import 'department_detail_page.dart';

class DepartmentPage extends ConsumerWidget {
  const DepartmentPage({super.key});

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Department?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete the "$name" department? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorBg,
              foregroundColor: AppColors.error,
              elevation: 0,
            ),
            onPressed: () {
              ref.read(departmentActionProvider.notifier).deleteDepartment(id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isPrivileged = user?.isPrivileged ?? false;

    final departmentsAsync = ref.watch(allDepartmentsProvider);
    final employeesAsync = ref.watch(allEmployeesProvider);
    final allEmployees = employeesAsync.asData?.value ?? const [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Departments'),
        centerTitle: false,
      ),
      floatingActionButton: isPrivileged
          ? FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const DepartmentFormDialog(),
                );
              },
              backgroundColor: AppColors.accentBlue,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text(
                'Add Department',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      body: AppBackground(
        child: departmentsAsync.when(
          data: (departments) {
            if (departments.isEmpty) {
              return const AppEmptyState(
                icon: Icons.business_outlined,
                title: 'No Departments Found',
                subtitle: 'Add a new department to get started.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: departments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final dept = departments[index];
                final members = employeesInDepartment(allEmployees, dept);
                final roleSummary = _roleSummary(members);
                var managerLabel = dept.managerName;
                if (managerLabel == null || managerLabel.isEmpty) {
                  final mgrs = members
                      .where(
                        (e) =>
                            e.appRole == AppRole.manager ||
                            e.appRole == AppRole.admin,
                      )
                      .toList();
                  if (mgrs.isNotEmpty) managerLabel = mgrs.first.displayName;
                }

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: isPrivileged
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  DepartmentDetailPage(department: dept),
                            ),
                          )
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.accentBlue.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.business_center_rounded,
                              color: AppColors.accentBlue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dept.name,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (members.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${members.length} member${members.length == 1 ? '' : 's'}'
                                    '${managerLabel != null ? ' · Mgr: $managerLabel' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.textTertiary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (roleSummary.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: roleSummary,
                                    ),
                                  ],
                                ] else
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                      'No members assigned',
                                      style: TextStyle(
                                        color: AppColors.textTertiary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isPrivileged) ...[
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) =>
                                      DepartmentFormDialog(department: dept),
                                );
                              },
                              icon: const Icon(
                                Icons.edit_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              tooltip: 'Edit',
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(
                                context,
                                ref,
                                dept.id,
                                dept.name,
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.error,
                                size: 20,
                              ),
                              tooltip: 'Delete',
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: AppShimmerList(itemCount: 4),
          ),
          error: (err, _) => Center(
            child: Text(
              'Error loading departments: $err',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ),
    );
  }
}

List<Widget> _roleSummary(List<UserEntity> members) {
  final counts = <AppRole, int>{};
  for (final m in members) {
    counts[m.appRole] = (counts[m.appRole] ?? 0) + 1;
  }
  const order = [
    AppRole.manager,
    AppRole.admin,
    AppRole.recruiter,
    AppRole.employee,
  ];
  return order
      .where((r) => (counts[r] ?? 0) > 0)
      .map((r) => _RoleChip(label: r.shortLabel, count: counts[r]!))
      .toList();
}

class _RoleChip extends StatelessWidget {
  final String label;
  final int count;
  const _RoleChip({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(
        '$count $label${count == 1 ? '' : 's'}',
        style: const TextStyle(
          color: AppColors.secondary,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
