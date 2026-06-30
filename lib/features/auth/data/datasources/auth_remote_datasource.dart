import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/notification_service.dart';
import '../models/user_model.dart';

/// Remote data source for authentication operations.
/// Directly interacts with Firebase Auth and Firestore.
abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String displayName,
  );
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updateProfileName(String newName);
  Future<void> changePassword(String currentPassword, String newPassword);
  Stream<UserModel?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersRef =>
      _firestore.collection(AppConstants.usersCollection);

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Authentication returned null user.',
      );
    }

    // Load the Firestore profile. Access requires an active, provisioned doc.
    final model = await _loadUserDocument(user);
    if (model == null) {
      await _firebaseAuth.signOut();
      throw FirebaseAuthException(
        code: 'account-inactive',
        message:
            'Your account is inactive or has not been set up. Please contact your administrator.',
      );
    }
    return model;
  }

  @override
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Registration returned null user.',
      );
    }

    // Update Firebase Auth display name
    await user.updateDisplayName(displayName);

    // Create Firestore user document
    final userModel = UserModel(
      uid: user.uid,
      email: email.trim(),
      displayName: displayName,
      createdAt: DateTime.now(),
    );

    await _usersRef.doc(user.uid).set(userModel.toFirestore());

    return userModel;
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    // Session resume: a missing or deactivated profile signs the user out.
    final model = await _loadUserDocument(user);
    if (model == null) {
      await _firebaseAuth.signOut();
      return null;
    }
    return model;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> updateProfileName(String newName) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No user logged in.',
      );
    }

    await user.updateDisplayName(newName.trim());
    await _usersRef.doc(user.uid).update({'displayName': newName.trim()});
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No user logged in.',
      );
    }

    // Re-authenticate
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);

    // Update password
    await user.updatePassword(newPassword);
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final model = await _loadUserDocument(user);
      if (model == null) {
        // Profile deleted/deactivated while signed in → sign out.
        await _firebaseAuth.signOut();
        return null;
      }
      return model;
    });
  }

  /// Loads the Firestore user document for an already-authenticated [user].
  ///
  /// Returns null when the account has no profile document or has been
  /// deactivated (`isActive == false`). Provisioning is intentionally NOT done
  /// here: a user document is created only by [signUpWithEmail] (self
  /// registration) or by an admin. This makes admin deletion (soft-delete via
  /// `isActive = false`) durable, instead of the document being silently
  /// re-created as a fresh 'employee' on the next sign-in.
  Future<UserModel?> _loadUserDocument(User user) async {
    final doc = await _usersRef.doc(user.uid).get();
    if (!doc.exists) return null;

    final userModel = UserModel.fromFirestore(doc);
    if (!userModel.isActive) return null;

    // Best-effort FCM token sync — never block sign-in if it fails.
    try {
      final fcmToken = await NotificationService().getToken();
      if (fcmToken != null && userModel.fcmToken != fcmToken) {
        await _usersRef.doc(user.uid).update({'fcmToken': fcmToken});
        return UserModel.fromEntity(userModel.copyWith(fcmToken: fcmToken));
      }
    } catch (_) {
      // Ignore token errors; the profile itself loaded fine.
    }
    return userModel;
  }
}
