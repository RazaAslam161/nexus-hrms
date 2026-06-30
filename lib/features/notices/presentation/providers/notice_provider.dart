import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/notice_repository.dart';
import '../../domain/entities/notice_entity.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepository();
});

// Stream of all notices
final allNoticesProvider = StreamProvider<List<NoticeEntity>>((ref) {
  return ref.watch(noticeRepositoryProvider).watchNotices();
});

// Action provider for CRUD
final noticeActionProvider =
    NotifierProvider<NoticeActionNotifier, AsyncValue<void>>(
      NoticeActionNotifier.new,
    );

class NoticeActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> addNotice(String title, String description) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(noticeRepositoryProvider)
          .createNotice(title: title, description: description);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateNotice(String id, String title, String description) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(noticeRepositoryProvider)
          .updateNotice(id: id, title: title, description: description);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteNotice(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(noticeRepositoryProvider).deleteNotice(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
