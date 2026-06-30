import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/rbac/rbac.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../employee/presentation/providers/admin_employee_provider.dart';
import '../../../projects/domain/entities/project_entity.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../../domain/department_members.dart';
import '../../domain/entities/department_entity.dart';

/// Super-admin view of a single department: manager, team + roles, projects and
/// current status. Reachable by tapping a department in the list.
class DepartmentDetailPage extends ConsumerWidget {
  final DepartmentEntity department;
  const DepartmentDetailPage({super.key, required this.department});

  bool _isManagerRole(AppRole r) =>
      r == AppRole.manager || r == AppRole.admin || r == AppRole.superAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeesAsync = ref.watch(allEmployeesProvider);
    final projectsAsync = ref.watch(projectsProvider);

    final allEmployees = employeesAsync.asData?.value ?? const <UserEntity>[];
    final allProjects = projectsAsync.asData?.value ?? const <ProjectEntity>[];

    final members = employeesInDepartment(allEmployees, department)
      ..sort((a, b) {
        // Managers first, then alphabetical.
        final am = _isManagerRole(a.appRole) ? 0 : 1;
        final bm = _isManagerRole(b.appRole) ? 0 : 1;
        if (am != bm) return am - bm;
        return a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        );
      });

    final managers = members.where((e) => _isManagerRole(e.appRole)).toList();

    final projects = allProjects
        .where(
          (p) => p.department.toLowerCase() == department.name.toLowerCase(),
        )
        .toList();
    final activeProjects = projects.where((p) => p.status == 'active').length;

    final loading = employeesAsync.isLoading || projectsAsync.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(department.name),
        centerTitle: false,
      ),
      body: AppBackground(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  _cover(
                    members.length,
                    managers.length,
                    projects.length,
                    activeProjects,
                  ),
                  const SizedBox(height: 24),

                  // ── Team grouped by role ──
                  ..._roleSections(members),

                  // ── Projects ──
                  SectionHeader(title: 'Projects (${projects.length})'),
                  const SizedBox(height: 12),
                  if (projects.isEmpty)
                    _emptyCard('No projects are linked to this department.')
                  else
                    ...projects.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _projectTile(p),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  List<Widget> _roleSections(List<UserEntity> members) {
    if (members.isEmpty) {
      return [
        const SectionHeader(title: 'Team'),
        const SizedBox(height: 12),
        _emptyCard('No employees are assigned to this department.'),
      ];
    }

    const sections = [
      (AppRole.manager, 'Managers'),
      (AppRole.admin, 'Administrators'),
      (AppRole.recruiter, 'Recruiters'),
      (AppRole.employee, 'Employees'),
    ];

    final widgets = <Widget>[];
    for (final (role, title) in sections) {
      final group = members.where((e) => e.appRole == role).toList()
        ..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
      if (group.isEmpty) continue;

      widgets.addAll([
        SectionHeader(title: '$title (${group.length})'),
        const SizedBox(height: 12),
        ...group.map(
          (m) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _personTile(m, highlight: role == AppRole.manager),
          ),
        ),
        const SizedBox(height: 20),
      ]);
    }
    return widgets;
  }

  Widget _cover(int members, int managers, int projects, int activeProjects) {
    final isActive = members > 0;
    return GlassCard(
      borderColor: AppColors.primary.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      department.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (department.managerName != null &&
                        department.managerName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Manager · ${department.managerName}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isActive
                                    ? AppColors.success
                                    : AppColors.textTertiary)
                                .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        isActive ? 'Active' : 'Unstaffed',
                        style: TextStyle(
                          color: isActive
                              ? AppColors.success
                              : AppColors.textTertiary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _stat('$members', 'Members'),
              _statDivider(),
              _stat('$managers', 'Managers'),
              _statDivider(),
              _stat('$activeProjects/$projects', 'Active proj.'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() =>
      Container(width: 1, height: 30, color: AppColors.border);

  Widget _personTile(UserEntity e, {bool highlight = false}) {
    final designation = (e.designation == null || e.designation!.isEmpty)
        ? e.appRole.defaultDesignation
        : e.designation!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          AppAvatar(
            photoUrl: e.photoUrl,
            initials: e.initials,
            size: 44,
            borderRadius: 13,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  designation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              e.appRole.shortLabel,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectTile(ProjectEntity p) {
    final color = _statusColor(p.status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  _statusLabel(p.status),
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (p.lead.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Lead · ${p.lead}',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: (p.progress.clamp(0, 100)) / 100,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${p.progress}% complete',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'planning':
        return AppColors.accentBlue;
      case 'onHold':
        return AppColors.warning;
      case 'completed':
        return AppColors.secondary;
      default:
        return AppColors.textTertiary;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'ACTIVE';
      case 'planning':
        return 'PLANNING';
      case 'onHold':
        return 'ON HOLD';
      case 'completed':
        return 'COMPLETED';
      default:
        return status.toUpperCase();
    }
  }
}
