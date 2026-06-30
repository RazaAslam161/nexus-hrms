import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/announcement_entity.dart';

class AnnouncementRepository {
  final FirebaseFirestore _firestore;
  AnnouncementRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ref => _firestore.collection('announcements');

  Stream<List<AnnouncementEntity>> watchAll() {
    return _ref
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs.map(AnnouncementEntity.fromFirestore).toList(),
        );
  }

  Future<void> create({
    required String title,
    required String content,
    required String audience,
    String? department,
    required bool published,
    required String authorName,
  }) async {
    final entity = AnnouncementEntity(
      id: '',
      title: title,
      content: content,
      audience: audience,
      department: audience == 'department' ? department : null,
      published: published,
      authorName: authorName,
      createdAt: DateTime.now(),
    );
    await _ref.add(entity.toCreateMap());
  }

  Future<void> update({
    required String id,
    required String title,
    required String content,
    required String audience,
    String? department,
    required bool published,
  }) async {
    await _ref.doc(id).update({
      'title': title.trim(),
      'content': content.trim(),
      'audience': audience,
      'department': audience == 'department' ? department : null,
      'published': published,
    });
  }

  Future<void> delete(String id) => _ref.doc(id).delete();

  Future<void> markRead(String id, String uid) => _ref.doc(id).update({
    'readBy': FieldValue.arrayUnion([uid]),
  });
}
