import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/recruitment_entities.dart';
import '../providers/recruitment_provider.dart';

class RecruitmentPage extends ConsumerWidget {
  const RecruitmentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canManage = user != null && user.can('recruitment.manage');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: const Text('Recruitment'),
          centerTitle: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Openings'),
              Tab(text: 'Pipeline'),
            ],
          ),
        ),
        body: AppBackground(
          child: TabBarView(
            children: [
              _OpeningsTab(canManage: canManage),
              _PipelineTab(canManage: canManage),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpeningsTab extends ConsumerWidget {
  final bool canManage;
  const _OpeningsTab({required this.canManage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jobsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Could not load openings',
        subtitle: '$e',
      ),
      data: (jobs) {
        if (jobs.isEmpty) {
          return const AppEmptyState(
            icon: Icons.work_outline_rounded,
            title: 'No openings published',
            subtitle: 'Open roles posted to the Careers page will appear here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          itemCount: jobs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (_, i) => _JobCard(job: jobs[i]),
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobEntity job;
  const _JobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final open = job.status == 'open';
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(
                label: open ? 'OPEN' : 'CLOSED',
                type: open ? StatusType.success : StatusType.neutral,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(icon: Icons.apartment_rounded, label: job.department),
              _Tag(icon: Icons.place_outlined, label: job.location),
              _Tag(icon: Icons.schedule_rounded, label: job.type),
              _Tag(
                icon: Icons.groups_rounded,
                label:
                    '${job.openings} ${job.openings == 1 ? "opening" : "openings"}',
              ),
            ],
          ),
          if (job.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              job.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Posted ${DateFormat('dd MMM yyyy').format(job.postedAt)}',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Tag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PipelineTab extends ConsumerWidget {
  final bool canManage;
  const _PipelineTab({required this.canManage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(applicantsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Could not load pipeline',
        subtitle: '$e',
      ),
      data: (applicants) {
        if (applicants.isEmpty) {
          return const AppEmptyState(
            icon: Icons.people_outline_rounded,
            title: 'No candidates yet',
            subtitle: 'Applicants flow through the hiring stages here.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            _StageSummary(applicants: applicants),
            const SizedBox(height: 16),
            for (final a in applicants) ...[
              _ApplicantCard(
                applicant: a,
                canManage: canManage,
                onMove: () => _move(context, ref, a),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    ApplicantEntity a,
  ) async {
    if (!canManage) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Move ${a.name}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in kPipelineStages)
                    ChoiceChip(
                      label: Text(s),
                      selected: a.stage == s,
                      onSelected: (_) async {
                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(ctx);
                        try {
                          await ref
                              .read(recruitmentActionProvider)
                              .moveApplicant(a.id, s);
                          navigator.pop();
                        } catch (e) {
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Could not move applicant: $e'),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageSummary extends StatelessWidget {
  final List<ApplicantEntity> applicants;
  const _StageSummary({required this.applicants});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in kPipelineStages)
            Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _stageColor(s).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _stageColor(s).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    '${applicants.where((a) => a.stage == s).length}',
                    style: TextStyle(
                      color: _stageColor(s),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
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

class _ApplicantCard extends StatelessWidget {
  final ApplicantEntity applicant;
  final bool canManage;
  final VoidCallback onMove;
  const _ApplicantCard({
    required this.applicant,
    required this.canManage,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: canManage ? onMove : null,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.2),
            child: Text(
              _initials(applicant.name),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  applicant.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  applicant.jobTitle,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _stageColor(applicant.stage).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              applicant.stage,
              style: TextStyle(
                color: _stageColor(applicant.stage),
                fontSize: 12,
                fontWeight: FontWeight.w700,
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

Color _stageColor(String stage) {
  switch (stage) {
    case 'Screening':
      return AppColors.secondary;
    case 'Interview':
      return AppColors.accentCyan;
    case 'Offer':
      return AppColors.warning;
    case 'Hired':
      return AppColors.success;
    case 'Rejected':
      return AppColors.error;
    default:
      return AppColors.primary;
  }
}
