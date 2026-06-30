import 'package:cloud_firestore/cloud_firestore.dart';

/// A recognition / kudos post in the company Pulse feed.
class PulseEntity {
  final String id;
  final String fromId;
  final String fromName;
  final String toName;
  final String
  value; // Teamwork | Innovation | Ownership | Customer First | Excellence
  final String message;
  final List<String> likedBy;
  final DateTime createdAt;

  const PulseEntity({
    required this.id,
    this.fromId = '',
    this.fromName = '',
    this.toName = '',
    this.value = 'Teamwork',
    this.message = '',
    this.likedBy = const [],
    required this.createdAt,
  });

  int get likes => likedBy.length;
  bool likedByMe(String uid) => likedBy.contains(uid);

  factory PulseEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PulseEntity(
      id: doc.id,
      fromId: data['fromId'] as String? ?? '',
      fromName: data['fromName'] as String? ?? 'Someone',
      toName: data['toName'] as String? ?? '',
      value: data['value'] as String? ?? 'Teamwork',
      message: data['message'] as String? ?? '',
      likedBy:
          (data['likedBy'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'fromId': fromId,
    'fromName': fromName,
    'toName': toName.trim(),
    'value': value,
    'message': message.trim(),
    'likedBy': likedBy,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

const List<String> kPulseValues = [
  'Teamwork',
  'Innovation',
  'Ownership',
  'Customer First',
  'Excellence',
];
