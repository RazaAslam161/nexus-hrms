import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

// ─────────────────────────────────────────────
// Dependency Providers
// ─────────────────────────────────────────────

/// Provides [FirebaseAuth] instance.
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Provides [FirebaseFirestore] instance.
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides [AuthRemoteDataSource].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

/// Provides [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
  );
});

// ─────────────────────────────────────────────
// Auth State Stream (for auto-redirect)
// ─────────────────────────────────────────────

/// Streams auth state changes from Firebase.
/// Used by the router to auto-redirect on login/logout.
final authStateChangesProvider = StreamProvider<UserEntity?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges;
});

/// Convenience provider for the current user (nullable).
final currentUserProvider = Provider<UserEntity?>((ref) {
  final asyncUser = ref.watch(authStateChangesProvider);
  return asyncUser.when(
    data: (user) => user,
    loading: () => null,
    error: (_, _) => null,
  );
});

// ─────────────────────────────────────────────
// Auth Controller (Notifier — Riverpod 3.x)
// ─────────────────────────────────────────────

/// Controls auth actions (login, register, logout, forgot password).
/// Exposes [AuthState] for the UI to react to.
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    _checkCurrentUser();
    return const AuthInitial();
  }

  /// Check if a user is already signed in (auto-login / persist session).
  Future<void> _checkCurrentUser() async {
    state = const AuthLoading(message: 'Checking session...');
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        state = AuthAuthenticated(user);
      } else {
        state = const AuthUnauthenticated();
      }
    } catch (e) {
      state = const AuthUnauthenticated();
    }
  }

  /// Sign in with email and password.
  Future<void> signIn({required String email, required String password}) async {
    state = const AuthLoading(message: 'Signing in...');
    try {
      final user = await _repository.signInWithEmail(
        email: email,
        password: password,
      );
      state = AuthAuthenticated(user);
    } catch (e) {
      state = AuthError(_extractMessage(e));
    }
  }

  /// Register with email, password, and display name.
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AuthLoading(message: 'Creating account...');
    try {
      final user = await _repository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      state = AuthAuthenticated(user);
    } catch (e) {
      state = AuthError(_extractMessage(e));
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    state = const AuthLoading(message: 'Signing out...');
    try {
      await _repository.signOut();
      state = const AuthUnauthenticated();
    } catch (e) {
      state = AuthError(_extractMessage(e));
    }
  }

  /// Update display name
  Future<void> updateProfileName(String newName) async {
    try {
      await _repository.updateProfileName(newName);
      // Refresh current user state
      await _checkCurrentUser();
    } catch (e) {
      throw Exception(_extractMessage(e));
    }
  }

  /// Change password
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      await _repository.changePassword(currentPassword, newPassword);
    } catch (e) {
      throw Exception(_extractMessage(e));
    }
  }

  /// Send password reset email.
  Future<void> sendPasswordReset(String email) async {
    state = const AuthLoading(message: 'Sending reset email...');
    try {
      await _repository.sendPasswordResetEmail(email);
      state = AuthPasswordResetSent(email);
    } catch (e) {
      state = AuthError(_extractMessage(e));
    }
  }

  /// Reset state to unauthenticated (e.g., after showing error).
  void clearError() {
    state = const AuthUnauthenticated();
  }

  /// Extract a user-friendly message from exceptions.
  String _extractMessage(Object e) {
    if (e is FirebaseAuthException) {
      return _firebaseAuthMessage(e.code);
    }
    if (e is FirebaseException) {
      return e.message ?? 'An unexpected error occurred.';
    }
    final msg = e.toString();
    // Strip 'Exception: ' prefix if present
    if (msg.startsWith('Exception: ')) return msg.substring(11);
    if (msg.contains('message: ')) {
      return msg.split('message: ').last.replaceAll(')', '').trim();
    }
    return msg;
  }

  String _firebaseAuthMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'account-inactive':
        return 'Your account is inactive or has not been set up. Please contact your administrator.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
