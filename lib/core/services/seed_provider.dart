import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import 'seed_service.dart';

final seedServiceProvider = Provider<SeedService>((ref) {
  return SeedService(ref.watch(firestoreProvider));
});

/// Automatically loads the demo dataset the first time a super-admin opens the
/// app while the core modules are still empty. This means every module shows
/// real content out of the box without any manual step. It is idempotent
/// (each collection is only seeded when empty) and never blocks the UI.
final autoSeedProvider = FutureProvider<bool>((ref) async {
  // Demo data must never be written to a production database. Auto-seeding on
  // first super-admin open is therefore restricted to debug builds. For a
  // deliberate one-off seed in another environment, use the manual trigger on
  // the Access page (seedActionProvider).
  if (!kDebugMode) return false;

  final user = ref.watch(currentUserProvider);
  if (user == null || !user.isSuperAdmin) return false;

  final db = ref.watch(firestoreProvider);
  final sample = await db.collection('users').doc('seed_emp_01').get();
  final wired = sample.data()?['departmentId'] != null;
  final fullRoster = await db.collection('users').doc('seed_emp_55').get();
  if (wired && fullRoster.exists) return false;

  await ref
      .read(seedServiceProvider)
      .seedAll(
        currentUid: user.uid,
        currentName: user.displayName,
        currentEmail: user.email,
      );
  return true;
});

/// Holds the result log of the last seed run (null until run once).
final seedActionProvider =
    NotifierProvider<SeedActionNotifier, AsyncValue<String?>>(
      SeedActionNotifier.new,
    );

class SeedActionNotifier extends Notifier<AsyncValue<String?>> {
  @override
  AsyncValue<String?> build() => const AsyncValue.data(null);

  Future<void> run() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = AsyncValue.error('You must be signed in.', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final summary = await ref
          .read(seedServiceProvider)
          .seedAll(
            currentUid: user.uid,
            currentName: user.displayName,
            currentEmail: user.email,
          );
      state = AsyncValue.data(summary);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
