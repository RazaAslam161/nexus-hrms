import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Concrete implementation of [AuthRepository].
/// Catches Firebase exceptions and converts them to domain [Failure]s.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({required this._remoteDataSource});

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.signInWithEmail(email, password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw FirebaseFailure(message: e.message ?? 'Firebase error occurred.');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      return await _remoteDataSource.signUpWithEmail(
        email,
        password,
        displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw FirebaseFailure(message: e.message ?? 'Firebase error occurred.');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } catch (e) {
      throw ServerFailure(message: 'Failed to sign out: ${e.toString()}');
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      return await _remoteDataSource.getCurrentUser();
    } catch (e) {
      throw ServerFailure(
        message: 'Failed to get current user: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _remoteDataSource.sendPasswordResetEmail(email);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseCode(e.code);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> updateProfileName(String newName) async {
    try {
      await _remoteDataSource.updateProfileName(newName);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw FirebaseFailure(message: e.message ?? 'Firebase error occurred.');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      await _remoteDataSource.changePassword(currentPassword, newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        throw const AuthFailure(message: 'Incorrect current password.');
      }
      throw AuthFailure.fromFirebaseCode(e.code);
    } on FirebaseException catch (e) {
      throw FirebaseFailure(message: e.message ?? 'Firebase error occurred.');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return _remoteDataSource.authStateChanges.map((model) => model);
  }
}
