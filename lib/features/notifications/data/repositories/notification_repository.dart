import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/notification_entity.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore;
  NotificationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ref => _firestore.collection('notifications');

  /// Streams notifications targeted at [uid]. Sorted client-side to avoid a
  /// composite index requirement.
  Stream<List<NotificationEntity>> watchForUser(String uid) {
    return _ref.where('userId', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(NotificationEntity.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> markRead(String id) => _ref.doc(id).update({'read': true});

  Future<void> markAllRead(String uid) async {
    // Single-field query (auto-indexed) + in-memory unread filter, so no
    // composite userId+read index is required.
    final snap = await _ref.where('userId', isEqualTo: uid).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['read'] != true) {
        batch.update(doc.reference, {'read': true});
      }
    }
    await batch.commit();
  }

  Future<void> delete(String id) => _ref.doc(id).delete();
}
