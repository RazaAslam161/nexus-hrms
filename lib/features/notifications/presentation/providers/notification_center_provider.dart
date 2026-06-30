import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/notification_repository.dart';
import '../../domain/entities/notification_entity.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(firestore: ref.watch(firestoreProvider));
});

final userNotificationsProvider = StreamProvider<List<NotificationEntity>>((
  ref,
) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchForUser(user.uid);
});

/// Count of unread notifications, handy for badges.
final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref
      .watch(userNotificationsProvider)
      .maybeWhen(
        data: (list) => list.where((n) => !n.read).length,
        orElse: () => 0,
      );
});

final notificationActionProvider = Provider<NotificationActions>(
  NotificationActions.new,
);

class NotificationActions {
  final Ref _ref;
  NotificationActions(this._ref);

  NotificationRepository get _repo => _ref.read(notificationRepositoryProvider);

  Future<void> markRead(String id) => _repo.markRead(id);

  Future<void> markAllRead() async {
    final uid = _ref.read(currentUserProvider)?.uid;
    if (uid != null) await _repo.markAllRead(uid);
  }

  Future<void> delete(String id) => _repo.delete(id);
}
