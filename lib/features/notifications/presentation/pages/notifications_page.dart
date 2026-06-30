import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/entities/notification_entity.dart';
import '../providers/notification_center_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userNotificationsProvider);
    final unread = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Notifications'),
        centerTitle: false,
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationActionProvider).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load notifications',
            subtitle: '$e',
          ),
          data: (items) {
            if (items.isEmpty) {
              return const AppEmptyState(
                icon: Icons.notifications_off_rounded,
                title: 'You are all caught up',
                subtitle:
                    'New alerts about leave, payroll and announcements will show here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final n = items[i];
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                  ),
                  onDismissed: (_) =>
                      ref.read(notificationActionProvider).delete(n.id),
                  child: _NotificationTile(
                    n: n,
                    onTap: () => n.read
                        ? null
                        : ref.read(notificationActionProvider).markRead(n.id),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationEntity n;
  final VoidCallback? onTap;
  const _NotificationTile({required this.n, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _visual(n.type);
    return GlassCard(
      onTap: onTap,
      backgroundColor: n.read
          ? AppColors.card
          : AppColors.primary.withValues(alpha: 0.07),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
                  ),
                ),
                if (n.body.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    n.body,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  DateFormat('dd MMM yyyy · hh:mm a').format(n.createdAt),
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (!n.read)
            Container(
              margin: const EdgeInsets.only(left: 8, top: 4),
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  (IconData, Color) _visual(String type) {
    switch (type) {
      case 'leave':
        return (Icons.event_available_rounded, AppColors.accentBlue);
      case 'payroll':
        return (Icons.payments_rounded, AppColors.success);
      case 'review':
        return (Icons.trending_up_rounded, AppColors.secondary);
      case 'announcement':
        return (Icons.campaign_rounded, AppColors.accentAmber);
      default:
        return (Icons.notifications_rounded, AppColors.primary);
    }
  }
}
