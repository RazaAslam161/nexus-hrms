import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../department/presentation/providers/department_provider.dart';
import '../../../employee/presentation/providers/admin_employee_provider.dart';
import '../../../payroll/presentation/providers/payroll_provider.dart';
import '../../../projects/presentation/providers/project_provider.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(allEmployeesProvider);
    final departments = ref.watch(allDepartmentsProvider);
    final payslips = ref.watch(allPayslipsProvider);
    final projects = ref.watch(projectsProvider);

    final empList = employees.asData?.value ?? [];
    final deptList = departments.asData?.value ?? [];
    final payList = payslips.asData?.value ?? [];
    final projList = projects.asData?.value ?? [];

    final activeHeadcount = empList.where((e) => e.isActive).length;
    final activeProjects = projList.where((p) => p.status == 'active').length;
    final payrollTotal = payList.fold<double>(0, (sum, p) => sum + p.netPay);

    // Headcount by department.
    final byDept = <String, int>{};
    for (final e in empList) {
      final d = (e.department == null || e.department!.isEmpty)
          ? 'Unassigned'
          : e.department!;
      byDept[d] = (byDept[d] ?? 0) + 1;
    }
    final deptBars = byDept.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Project status distribution.
    final statusCounts = <String, int>{
      'planning': projList.where((p) => p.status == 'planning').length,
      'active': projList.where((p) => p.status == 'active').length,
      'onHold': projList.where((p) => p.status == 'onHold').length,
      'completed': projList.where((p) => p.status == 'completed').length,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Analytics'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  icon: Icons.groups_rounded,
                  value: '$activeHeadcount',
                  label: 'Active headcount',
                ),
                StatCard(
                  icon: Icons.apartment_rounded,
                  value: '${deptList.length}',
                  label: 'Departments',
                  accentColor: AppColors.secondary,
                ),
                StatCard(
                  icon: Icons.view_kanban_rounded,
                  value: '$activeProjects',
                  label: 'Active projects',
                  accentColor: AppColors.accentCyan,
                ),
                StatCard(
                  icon: Icons.payments_rounded,
                  value: 'Rs ${NumberFormat.compact().format(payrollTotal)}',
                  label: 'Payroll disbursed',
                  accentColor: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Headcount by department',
              subtitle: 'Distribution across teams',
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: deptBars.isEmpty
                  ? const _NoData()
                  : Column(
                      children: [
                        for (final entry in deptBars.take(6))
                          _BarRow(
                            label: entry.key,
                            value: entry.value,
                            max: deptBars.first.value,
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Project portfolio',
              subtitle: 'Delivery status mix',
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: projList.isEmpty
                  ? const _NoData()
                  : Column(
                      children: [
                        _StatusRow(
                          label: 'Planning',
                          count: statusCounts['planning']!,
                          total: projList.length,
                          color: AppColors.secondary,
                        ),
                        _StatusRow(
                          label: 'In Progress',
                          count: statusCounts['active']!,
                          total: projList.length,
                          color: AppColors.primary,
                        ),
                        _StatusRow(
                          label: 'On Hold',
                          count: statusCounts['onHold']!,
                          total: projList.length,
                          color: AppColors.warning,
                        ),
                        _StatusRow(
                          label: 'Completed',
                          count: statusCounts['completed']!,
                          total: projList.length,
                          color: AppColors.success,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  const _BarRow({required this.label, required this.value, required this.max});

  @override
  Widget build(BuildContext context) {
    final fraction = max == 0 ? 0.0 : value / max;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Container(height: 12, color: AppColors.surface),
                  FractionallySizedBox(
                    widthFactor: fraction.clamp(0.04, 1.0),
                    child: Container(
                      height: 12,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  const _StatusRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (count / total * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            '$count  ·  $pct%',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'Not enough data yet',
          style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
        ),
      ),
    );
  }
}
