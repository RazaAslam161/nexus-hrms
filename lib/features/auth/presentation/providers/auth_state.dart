import '../../domain/entities/user_entity.dart';

/// Immutable auth state for the presentation layer.
/// Covers all possible states: initial, loading, authenticated, unauthenticated, error.
sealed class AuthState {
  const AuthState();
}

/// App just launched, auth status unknown.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Auth operation in progress (login, register, etc.).
class AuthLoading extends AuthState {
  final String? message;
  const AuthLoading({this.message});
}

/// User is authenticated.
class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}

/// User is not authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Auth operation failed.
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

/// Password reset email sent successfully.
class AuthPasswordResetSent extends AuthState {
  final String email;
  const AuthPasswordResetSent(this.email);
}
