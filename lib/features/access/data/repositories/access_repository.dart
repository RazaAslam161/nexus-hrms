import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';

/// Manages company logins (the `users` collection). New Firebase Auth accounts
/// must be created through sign-up or the Firebase console, but role, active
/// status and fine-grained permissions are governed here.
class AccessRepository {
  final FirebaseFirestore _firestore;
  AccessRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ref => _firestore.collection('users');

  Stream<List<UserEntity>> watchUsers() {
    return _ref.snapshots().map((snap) {
      final users = snap.docs.map(UserModel.fromFirestore).toList();
      users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return users;
    });
  }

  Future<void> updateAccess({
    required String uid,
    String? role,
    bool? isActive,
    List<String>? permissions,
  }) async {
    final data = <String, dynamic>{};
    if (role != null) data['role'] = role;
    if (isActive != null) data['isActive'] = isActive;
    if (permissions != null) data['permissions'] = permissions;
    if (data.isEmpty) return;
    await _ref.doc(uid).update(data);
  }
}
