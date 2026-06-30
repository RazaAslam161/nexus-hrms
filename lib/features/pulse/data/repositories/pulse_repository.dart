import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/pulse_entity.dart';

class PulseRepository {
  PulseRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference get _ref => _firestore.collection('pulse');

  Stream<List<PulseEntity>> watchAll() {
    return _ref
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PulseEntity.fromFirestore).toList());
  }

  Future<void> create(PulseEntity entry) async {
    await _ref.add(entry.toCreateMap());
  }

  Future<void> toggleLike(String id, String uid, bool liked) async {
    await _ref.doc(id).update({
      'likedBy': liked
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
    });
  }

  Future<void> delete(String id) async {
    await _ref.doc(id).delete();
  }
}
