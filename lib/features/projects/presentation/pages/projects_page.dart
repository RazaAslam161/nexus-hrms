import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/project_entity.dart';
import '../providers/project_provider.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canManage =
        user != null &&
        (user.can('projects.create') || user.can('projects.update'));
    final async = ref.watch(projectsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Projects'),
        centerTitle: false,
      ),
      body: AppBackground(
        showGrid: false,
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load projects',
            subtitle: '$e',
          ),
          data: (projects) {
            if (projects.isEmpty) {
              return const AppEmptyState(
                icon: Icons.view_kanban_rounded,
                title: 'No projects yet',
                subtitle:
                    'Delivery projects across the studio will appear on this board.',
              );
            }
            return Column(
              children: [
                _Summary(projects: projects),
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      for (final status in kProjectStatuses)
                        _KanbanColumn(
                          status: status,
                          projects: projects
                              .where((p) => p.status == status)
                              .toList(),
                          canManage: canManage,
                          onCardTap: (p) =>
                              _openDetail(context, ref, p, canManage),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openDetail(
    BuildContext context,
    WidgetRef ref,
    ProjectEntity p,
    bool canManage,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ProjectDetailSheet(project: p, canManage: canManage),
    );
  }
}

class _Summary extends StatelessWidget {
  final List<ProjectEntity> projects;
  const _Summary({required this.projects});

  @override
  Widget build(BuildContext context) {
    final active = projects.where((p) => p.status == 'active').length;
    final avg = projects.isEmpty
        ? 0
        : (projects.map((p) => p.progress).reduce((a, b) => a + b) /
                  projects.length)
              .round();
    final atRisk = projects
        .where(
          (p) =>
              p.dueDate != null &&
              p.dueDate!.isBefore(
                DateTime.now().add(const Duration(days: 7)),
              ) &&
              p.status != 'completed',
        )
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          _Chip(label: 'Active', value: '$active', color: AppColors.primary),
          const SizedBox(width: 10),
          _Chip(
            label: 'Avg progress',
            value: '$avg%',
            color: AppColors.success,
          ),
          const SizedBox(width: 10),
          _Chip(label: 'Due soon', value: '$atRisk', color: AppColors.warning),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Chip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String status;
  final List<ProjectEntity> projects;
  final bool canManage;
  final ValueChanged<ProjectEntity> onCardTap;

  const _KanbanColumn({
    required this.status,
    required this.projects,
    required this.canManage,
    required this.onCardTap,
  });

  Color get _accent {
    switch (status) {
      case 'active':
        return AppColors.primary;
      case 'onHold':
        return AppColors.warning;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  projectStatusLabel(status),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${projects.length}',
                    style: TextStyle(
                      color: _accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: projects.isEmpty
                ? const Center(
                    child: Text(
                      'Nothing here',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    itemCount: projects.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ProjectCard(
                      project: projects[i],
                      accent: _accent,
                      onTap: () => onCardTap(projects[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectEntity project;
  final Color accent;
  final VoidCallback onTap;

  const _ProjectCard({
    required this.project,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _PriorityDot(priority: project.priority),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (project.client.isNotEmpty ||
                  project.department.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  [
                    if (project.client.isNotEmpty) project.client,
                    if (project.department.isNotEmpty) project.department,
                  ].join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: project.progress / 100,
                  minHeight: 6,
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${project.progress}%',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (project.dueDate != null) ...[
                    const Icon(
                      Icons.flag_outlined,
                      size: 13,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd MMM').format(project.dueDate!),
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
              if (project.team.isNotEmpty) ...[
                const SizedBox(height: 12),
                _TeamAvatars(team: project.team),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityDot extends StatelessWidget {
  final String priority;
  const _PriorityDot({required this.priority});

  @override
  Widget build(BuildContext context) {
    final color = priority == 'high'
        ? AppColors.error
        : priority == 'low'
        ? AppColors.textTertiary
        : AppColors.warning;
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _TeamAvatars extends StatelessWidget {
  final List<String> team;
  const _TeamAvatars({required this.team});

  @override
  Widget build(BuildContext context) {
    final shown = team.take(4).toList();
    return SizedBox(
      height: 26,
      child: Stack(
        children: [
          for (int i = 0; i < shown.length; i++)
            Positioned(
              left: i * 18.0,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials(shown[i]),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (team.length > 4)
            Positioned(
              left: shown.length * 18.0,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+${team.length - 4}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}

class _ProjectDetailSheet extends ConsumerWidget {
  final ProjectEntity project;
  final bool canManage;
  const _ProjectDetailSheet({required this.project, required this.canManage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              project.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (project.client.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                project.client,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (project.description.isNotEmpty)
              Text(
                project.description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                _Meta(
                  icon: Icons.person_outline_rounded,
                  label: 'Lead',
                  value: project.lead.isEmpty ? '—' : project.lead,
                ),
                _Meta(
                  icon: Icons.apartment_rounded,
                  label: 'Department',
                  value: project.department.isEmpty ? '—' : project.department,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Meta(
                  icon: Icons.flag_outlined,
                  label: 'Due',
                  value: project.dueDate == null
                      ? '—'
                      : DateFormat('dd MMM yyyy').format(project.dueDate!),
                ),
                _Meta(
                  icon: Icons.event_available_outlined,
                  label: 'Started',
                  value: project.startDate == null
                      ? '—'
                      : DateFormat('dd MMM yyyy').format(project.startDate!),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Meta(
                  icon: Icons.priority_high_rounded,
                  label: 'Priority',
                  value:
                      project.priority[0].toUpperCase() +
                      project.priority.substring(1),
                ),
                _Meta(
                  icon: Icons.payments_outlined,
                  label: 'Budget',
                  value: project.budget <= 0
                      ? '—'
                      : 'Rs ${NumberFormat.decimalPattern().format(project.budget)}',
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Progress  ${project.progress}%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: project.progress / 100,
                minHeight: 8,
                backgroundColor: AppColors.surface,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
            if (canManage) ...[
              const SizedBox(height: 22),
              const Text(
                'Move to',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in kProjectStatuses)
                    ChoiceChip(
                      label: Text(projectStatusLabel(s)),
                      selected: project.status == s,
                      onSelected: (_) {
                        ref
                            .read(projectActionProvider.notifier)
                            .setStatus(project.id, s);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Meta({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
