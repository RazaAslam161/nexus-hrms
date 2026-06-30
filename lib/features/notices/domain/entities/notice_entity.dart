import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeEntity {
  final String id;
  final String title;
  final String description;
  final DateTime date;

  const NoticeEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
  });

  factory NoticeEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NoticeEntity(
      id: doc.id,
      title: data['title'] as String? ?? 'No Title',
      description: data['description'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
    };
  }
}
