import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/announcement_repository.dart';
import '../../domain/entities/announcement_entity.dart';

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository(firestore: ref.watch(firestoreProvider));
});

final announcementsProvider = StreamProvider<List<AnnouncementEntity>>((ref) {
  return ref.watch(announcementRepositoryProvider).watchAll();
});

final announcementActionProvider =
    NotifierProvider<AnnouncementActionNotifier, AsyncValue<void>>(
      AnnouncementActionNotifier.new,
    );

class AnnouncementActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  AnnouncementRepository get _repo => ref.read(announcementRepositoryProvider);

  Future<void> add({
    required String title,
    required String content,
    required String audience,
    String? department,
    required bool published,
  }) async {
    state = const AsyncValue.loading();
    try {
      final author = ref.read(currentUserProvider)?.displayName ?? 'Admin';
      await _repo.create(
        title: title,
        content: content,
        audience: audience,
        department: department,
        published: published,
        authorName: author,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> edit({
    required String id,
    required String title,
    required String content,
    required String audience,
    String? department,
    required bool published,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.update(
        id: id,
        title: title,
        content: content,
        audience: audience,
        department: department,
        published: published,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> remove(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repo.delete(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markRead(String id) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    try {
      await _repo.markRead(id, uid);
    } catch (_) {
      // best-effort; ignore read-receipt failures
    }
  }
}
