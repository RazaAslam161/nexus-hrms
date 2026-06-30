import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/gig_repository.dart';
import '../../domain/entities/gig_entity.dart';

final gigRepositoryProvider = Provider<GigRepository>((ref) {
  return GigRepository(firestore: ref.watch(firestoreProvider));
});

final gigsProvider = StreamProvider<List<GigEntity>>((ref) {
  return ref.watch(gigRepositoryProvider).watchAll();
});

final gigActionProvider = NotifierProvider<GigActionNotifier, AsyncValue<void>>(
  GigActionNotifier.new,
);

class GigActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  GigRepository get _repo => ref.read(gigRepositoryProvider);

  Future<void> add({
    required String title,
    required String description,
    required String status,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(currentUserProvider);
      await _repo.create(
        title: title,
        description: description,
        status: status,
        ownerId: user?.uid ?? '',
        ownerName: user?.displayName ?? '',
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> edit({
    required String id,
    required String title,
    required String description,
    required String status,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.update(
        id: id,
        title: title,
        description: description,
        status: status,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleStatus(GigEntity gig) async {
    await _repo.setStatus(gig.id, gig.status == 'open' ? 'closed' : 'open');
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

  Future<void> apply(String id) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    await _repo.apply(id, uid);
  }
}
