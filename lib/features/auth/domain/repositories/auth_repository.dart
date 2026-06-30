import '../entities/user_entity.dart';

/// Abstract contract for authentication operations.
/// Implemented in the data layer — domain knows nothing about Firebase.
abstract class AuthRepository {
  /// Signs in with email and password.
  /// Returns [UserEntity] on success, throws on failure.
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates a new account and Firestore user document.
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  /// Signs out the current user.
  Future<void> updateProfileName(String newName);
  Future<void> changePassword(String currentPassword, String newPassword);

  Future<void> signOut();

  /// Returns the currently authenticated user, or null.
  Future<UserEntity?> getCurrentUser();

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email);

  /// Stream of auth state changes (user or null).
  Stream<UserEntity?> get authStateChanges;
}
