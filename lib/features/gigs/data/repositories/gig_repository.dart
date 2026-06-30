import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gig_entity.dart';

class GigRepository {
  final FirebaseFirestore _firestore;
  GigRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ref => _firestore.collection('gigs');

  Stream<List<GigEntity>> watchAll() {
    return _ref
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map(GigEntity.fromFirestore).toList());
  }

  Future<void> create({
    required String title,
    required String description,
    required String status,
    required String ownerId,
    required String ownerName,
  }) async {
    final gig = GigEntity(
      id: '',
      title: title,
      description: description,
      status: status,
      ownerId: ownerId,
      ownerName: ownerName,
      createdAt: DateTime.now(),
    );
    await _ref.add(gig.toCreateMap());
  }

  Future<void> update({
    required String id,
    required String title,
    required String description,
    required String status,
  }) async {
    await _ref.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      'status': status,
    });
  }

  Future<void> setStatus(String id, String status) =>
      _ref.doc(id).update({'status': status});

  Future<void> delete(String id) => _ref.doc(id).delete();

  Future<void> apply(String id, String uid) => _ref.doc(id).update({
    'applicants': FieldValue.arrayUnion([uid]),
  });
}
