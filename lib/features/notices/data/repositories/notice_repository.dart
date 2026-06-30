import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/notice_entity.dart';

class NoticeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _noticesRef => _firestore.collection('notices');

  /// Streams all notices, ordered by newest first.
  Stream<List<NoticeEntity>> watchNotices() {
    return _noticesRef
        .orderBy('date', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map(NoticeEntity.fromFirestore).toList();
        });
  }

  /// Creates a new notice.
  Future<void> createNotice({
    required String title,
    required String description,
  }) async {
    final newNotice = NoticeEntity(
      id: '',
      title: title.trim(),
      description: description.trim(),
      date: DateTime.now(),
    );

    await _noticesRef.add(newNotice.toFirestore());
  }

  /// Updates an existing notice.
  Future<void> updateNotice({
    required String id,
    required String title,
    required String description,
  }) async {
    await _noticesRef.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  /// Permanently deletes a notice.
  Future<void> deleteNotice(String id) async {
    await _noticesRef.doc(id).delete();
  }
}
