import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/pulse_repository.dart';
import '../../domain/entities/pulse_entity.dart';

final pulseRepositoryProvider = Provider<PulseRepository>((ref) {
  return PulseRepository(firestore: ref.watch(firestoreProvider));
});

final pulseProvider = StreamProvider<List<PulseEntity>>((ref) {
  return ref.watch(pulseRepositoryProvider).watchAll();
});

final pulseActionProvider =
    NotifierProvider<PulseActionNotifier, AsyncValue<void>>(
      PulseActionNotifier.new,
    );

class PulseActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  PulseRepository get _repo => ref.read(pulseRepositoryProvider);

  Future<void> give({
    required String toName,
    required String value,
    required String message,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(currentUserProvider);
      await _repo.create(
        PulseEntity(
          id: '',
          fromId: user?.uid ?? '',
          fromName: user?.displayName ?? 'Someone',
          toName: toName,
          value: value,
          message: message,
          createdAt: DateTime.now(),
        ),
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleLike(PulseEntity entry) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    await _repo.toggleLike(entry.id, uid, entry.likedByMe(uid));
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
  }
}
