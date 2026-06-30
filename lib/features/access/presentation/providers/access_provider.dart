import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/access_repository.dart';

final accessRepositoryProvider = Provider<AccessRepository>((ref) {
  return AccessRepository(firestore: ref.watch(firestoreProvider));
});

final managedUsersProvider = StreamProvider<List<UserEntity>>((ref) {
  return ref.watch(accessRepositoryProvider).watchUsers();
});

final accessActionProvider =
    NotifierProvider<AccessActionNotifier, AsyncValue<void>>(
      AccessActionNotifier.new,
    );

class AccessActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> updateAccess({
    required String uid,
    String? role,
    bool? isActive,
    List<String>? permissions,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(accessRepositoryProvider)
          .updateAccess(
            uid: uid,
            role: role,
            isActive: isActive,
            permissions: permissions,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
