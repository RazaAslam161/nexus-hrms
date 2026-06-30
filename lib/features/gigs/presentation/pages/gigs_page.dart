import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/gig_entity.dart';
import '../providers/gig_provider.dart';
import '../widgets/gig_form_dialog.dart';

class GigsPage extends ConsumerWidget {
  const GigsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canManage =
        user != null && (user.can('gigs.create') || user.can('gigs.manage'));
    final canApply = user != null && user.can('gigs.read');
    final async = ref.watch(gigsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Internal Gigs'),
        centerTitle: false,
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const GigFormDialog(),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Post gig'),
            )
          : null,
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load gigs',
            subtitle: '$e',
          ),
          data: (gigs) {
            if (gigs.isEmpty) {
              return const AppEmptyState(
                icon: Icons.bolt_rounded,
                title: 'No internal gigs yet',
                subtitle:
                    'Open collaborations and side projects across the company will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: gigs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) => _GigCard(
                gig: gigs[i],
                canManage: canManage,
                canApply: canApply,
                currentUid: user?.uid ?? '',
                onEdit: () => showDialog(
                  context: context,
                  builder: (_) => GigFormDialog(gig: gigs[i]),
                ),
                onToggle: () =>
                    ref.read(gigActionProvider.notifier).toggleStatus(gigs[i]),
                onDelete: () => _confirmDelete(context, ref, gigs[i]),
                onApply: () =>
                    ref.read(gigActionProvider.notifier).apply(gigs[i].id),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    GigEntity g,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete gig'),
        content: Text('Delete "${g.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(gigActionProvider.notifier).remove(g.id);
  }
}

class _GigCard extends StatelessWidget {
  final GigEntity gig;
  final bool canManage;
  final bool canApply;
  final String currentUid;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onApply;

  const _GigCard({
    required this.gig,
    required this.canManage,
    required this.canApply,
    required this.currentUid,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final applied = gig.hasApplied(currentUid);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  gig.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(label: _label(gig.status), type: _type(gig.status)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            gig.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  gig.ownerName.isNotEmpty ? gig.ownerName : 'Unassigned',
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ),
              if (canManage)
                Text(
                  '${gig.applicants.length} applied',
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (canManage)
            Row(
              children: [
                _SmallBtn(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  onTap: onEdit,
                ),
                const SizedBox(width: 8),
                _SmallBtn(
                  icon: gig.status == 'open'
                      ? Icons.lock_outline_rounded
                      : Icons.lock_open_rounded,
                  label: gig.status == 'open' ? 'Close' : 'Re-open',
                  onTap: onToggle,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 20,
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (gig.status != 'open' || !canApply || applied)
                    ? null
                    : onApply,
                child: Text(
                  gig.status != 'open'
                      ? 'Closed'
                      : applied
                      ? 'Applied'
                      : 'Apply',
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _label(String s) {
    switch (s) {
      case 'inProgress':
        return 'IN PROGRESS';
      case 'completed':
        return 'COMPLETED';
      case 'closed':
        return 'CLOSED';
      default:
        return 'OPEN';
    }
  }

  StatusType _type(String s) {
    switch (s) {
      case 'completed':
        return StatusType.success;
      case 'inProgress':
        return StatusType.info;
      case 'closed':
        return StatusType.neutral;
      default:
        return StatusType.warning;
    }
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SmallBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
