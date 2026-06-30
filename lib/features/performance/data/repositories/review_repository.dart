import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/review_entity.dart';

class ReviewRepository {
  ReviewRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference get _ref => _firestore.collection('performance');

  // Review authoring (create/delete) is intentionally not implemented in v1 —
  // the Performance module is read-only/preview. See README "Roadmap".

  Stream<List<ReviewEntity>> watchAll() {
    return _ref
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReviewEntity.fromFirestore).toList());
  }
}
