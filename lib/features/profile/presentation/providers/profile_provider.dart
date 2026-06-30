import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

/// Live stream of the signed-in user's Firestore profile document. Unlike the
/// auth stream (which only fires on sign-in/out), this re-emits whenever the
/// `users/{uid}` doc changes — so inline profile edits reflect immediately.
final myProfileStreamProvider = StreamProvider<UserEntity?>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  if (uid == null) return Stream.value(null);
  final db = ref.watch(firestoreProvider);
  return db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
});

final profileActionProvider =
    NotifierProvider<ProfileActionNotifier, AsyncValue<void>>(
      ProfileActionNotifier.new,
    );

class ProfileActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> updateName(String newName) async {
    state = const AsyncValue.loading();
    try {
      final authNotifier = ref.read(authControllerProvider.notifier);
      await authNotifier.updateProfileName(newName);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Updates editable profile fields on the user's Firestore document. The
  /// auth display name is also synced when [displayName] changes.
  Future<void> updateDetails({
    String? displayName,
    String? phoneNumber,
    String? designation,
  }) async {
    state = const AsyncValue.loading();
    try {
      final uid = ref.read(currentUserProvider)?.uid;
      if (uid == null) throw Exception('Not signed in.');
      final db = ref.read(firestoreProvider);

      final data = <String, dynamic>{};
      if (displayName != null && displayName.trim().isNotEmpty) {
        data['displayName'] = displayName.trim();
        final parts = displayName.trim().split(RegExp(r'\s+'));
        data['firstName'] = parts.first;
        data['lastName'] = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      }
      if (phoneNumber != null) data['phoneNumber'] = phoneNumber.trim();
      if (designation != null) data['designation'] = designation.trim();

      if (data.isNotEmpty) {
        await db.collection('users').doc(uid).update(data);
      }
      if (displayName != null && displayName.trim().isNotEmpty) {
        await ref
            .read(authControllerProvider.notifier)
            .updateProfileName(displayName.trim());
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Saves (or clears, when [dataUrl] is null) the user's profile picture on
  /// their Firestore document. The photo is stored inline as a base64 data URL
  /// so no Firebase Storage bucket/rules are required.
  Future<void> updatePhoto(String? dataUrl) async {
    state = const AsyncValue.loading();
    try {
      // Firestore documents are capped at ~1 MB. Fail fast with a clear message
      // rather than letting an oversized inline photo silently break the write.
      if (dataUrl != null && dataUrl.length > 900 * 1024) {
        throw Exception('Image is too large. Please choose a smaller photo.');
      }
      final uid = ref.read(currentUserProvider)?.uid;
      if (uid == null) throw Exception('Not signed in.');
      final db = ref.read(firestoreProvider);
      await db.collection('users').doc(uid).update({'photoUrl': dataUrl});
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    state = const AsyncValue.loading();
    try {
      final authNotifier = ref.read(authControllerProvider.notifier);
      await authNotifier.changePassword(currentPassword, newPassword);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
