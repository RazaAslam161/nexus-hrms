import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';

class AdminEmployeeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersRef =>
      _firestore.collection(AppConstants.usersCollection);

  /// Streams all users (excluding the active admin themselves if desired, but returning all for now)
  Stream<List<UserEntity>> watchAllEmployees() {
    return _usersRef.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map(UserModel.fromFirestore)
          .where((e) => e.isActive)
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Creates a new employee using a secondary Firebase App instance.
  /// This prevents the Admin from being automatically logged out of their current session.
  Future<void> createEmployee({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String? department,
    String? designation,
  }) async {
    FirebaseApp? secondaryApp;
    try {
      // Initialize a secondary app with the primary app's options
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      // Create the auth credential on the secondary app
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw Exception('Failed to create employee auth account.');
      }

      // Write the document to the main app's Firestore
      final userModel = UserModel(
        uid: user.uid,
        email: email.trim(),
        displayName: displayName.trim(),
        role: role,
        department: department,
        designation: designation,
        createdAt: DateTime.now(),
      );

      await _usersRef.doc(user.uid).set(userModel.toFirestore());
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Authentication error occurred.');
    } finally {
      // Always safely delete the secondary app instance to free resources
      await secondaryApp?.delete();
    }
  }

  /// Updates an existing employee's Firestore document.
  Future<void> updateEmployee({
    required String uid,
    required String displayName,
    required String role,
    String? department,
    String? designation,
  }) async {
    await _usersRef.doc(uid).update({
      'displayName': displayName.trim(),
      'role': role,
      'department': department,
      'designation': designation,
    });
  }

  /// Soft deletes an employee by marking isActive = false.
  /// Hard deleting the Auth credential requires re-authentication, which we avoid client-side.
  Future<void> deleteEmployee(String uid) async {
    // Soft delete to preserve relational history (attendance/leaves)
    await _usersRef.doc(uid).update({'isActive': false});
  }
}
