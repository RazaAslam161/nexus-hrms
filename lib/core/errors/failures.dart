/// Base class for all failures in the app.
/// Used in the domain layer for error handling via Either pattern.
abstract class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

/// Server/API related failures.
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Firebase-specific failures.
class FirebaseFailure extends Failure {
  const FirebaseFailure({required super.message, super.code});
}

/// Authentication failures.
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.fromFirebaseCode(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthFailure(
          message: 'No account found with this email.',
          code: 'user-not-found',
        );
      case 'wrong-password':
        return const AuthFailure(
          message: 'Incorrect password. Please try again.',
          code: 'wrong-password',
        );
      case 'email-already-in-use':
        return const AuthFailure(
          message: 'An account already exists with this email.',
          code: 'email-already-in-use',
        );
      case 'weak-password':
        return const AuthFailure(
          message: 'Password is too weak. Use at least 8 characters.',
          code: 'weak-password',
        );
      case 'invalid-email':
        return const AuthFailure(
          message: 'Invalid email address format.',
          code: 'invalid-email',
        );
      case 'too-many-requests':
        return const AuthFailure(
          message: 'Too many attempts. Please try again later.',
          code: 'too-many-requests',
        );
      default:
        return AuthFailure(
          message: 'Authentication failed. ($code)',
          code: code,
        );
    }
  }
}

/// Cache/local storage failures.
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

/// Network connectivity failures.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code = 'no-connection',
  });
}
