import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/announcement_entity.dart';
import '../providers/announcement_provider.dart';
import '../widgets/announcement_form_dialog.dart';

class AnnouncementsPage extends ConsumerWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canManage =
        user != null &&
        (user.can('announcements.publish') || user.can('announcements.manage'));
    final async = ref.watch(announcementsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Announcements'),
        centerTitle: false,
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const AnnouncementFormDialog(),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New'),
            )
          : null,
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load announcements',
            subtitle: '$e',
          ),
          data: (items) {
            final visible = canManage
                ? items
                : items.where((a) => a.published).toList();
            if (visible.isEmpty) {
              return const AppEmptyState(
                icon: Icons.campaign_rounded,
                title: 'No announcements yet',
                subtitle:
                    'Company-wide announcements will appear here as they are published.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) => _AnnouncementCard(
                item: visible[i],
                canManage: canManage,
                currentUid: user?.uid ?? '',
                onEdit: () => showDialog(
                  context: context,
                  builder: (_) =>
                      AnnouncementFormDialog(announcement: visible[i]),
                ),
                onDelete: () => _confirmDelete(context, ref, visible[i]),
                onMarkRead: () => ref
                    .read(announcementActionProvider.notifier)
                    .markRead(visible[i].id),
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
    AnnouncementEntity a,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete announcement'),
        content: Text('Delete "${a.title}"? This cannot be undone.'),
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
    if (ok == true) {
      await ref.read(announcementActionProvider.notifier).remove(a.id);
    }
  }
}

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementEntity item;
  final bool canManage;
  final String currentUid;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMarkRead;

  const _AnnouncementCard({
    required this.item,
    required this.canManage,
    required this.currentUid,
    required this.onEdit,
    required this.onDelete,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = item.isReadBy(currentUid);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.authorName.isNotEmpty ? '${item.authorName} · ' : ''}${DateFormat('dd MMM yyyy').format(item.createdAt)}',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.published)
                const StatusBadge(label: 'DRAFT', type: StatusType.warning),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.content,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Chip(
                icon: item.audience == 'department'
                    ? Icons.apartment_rounded
                    : Icons.public_rounded,
                label: item.audience == 'department'
                    ? (item.department ?? 'Department')
                    : 'Everyone',
              ),
              const Spacer(),
              if (canManage) ...[
                Text(
                  '${item.readBy.length} read',
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.secondary,
                    size: 18,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 18,
                  ),
                ),
              ] else if (isRead)
                const StatusBadge(label: 'READ', type: StatusType.success)
              else
                TextButton.icon(
                  onPressed: onMarkRead,
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text('Mark read'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textTertiary),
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
