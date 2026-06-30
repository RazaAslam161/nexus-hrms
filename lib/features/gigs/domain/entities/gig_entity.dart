import 'package:cloud_firestore/cloud_firestore.dart';

class GigEntity {
  final String id;
  final String title;
  final String description;
  final String status; // open | inProgress | completed | closed
  final String ownerId;
  final String ownerName;
  final List<String> applicants;
  final DateTime createdAt;

  const GigEntity({
    required this.id,
    required this.title,
    required this.description,
    this.status = 'open',
    this.ownerId = '',
    this.ownerName = '',
    this.applicants = const [],
    required this.createdAt,
  });

  bool hasApplied(String uid) => applicants.contains(uid);

  factory GigEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GigEntity(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled gig',
      description: data['description'] as String? ?? '',
      status: data['status'] as String? ?? 'open',
      ownerId: data['ownerId'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
      applicants:
          (data['applicants'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'title': title.trim(),
    'description': description.trim(),
    'status': status,
    'ownerId': ownerId,
    'ownerName': ownerName,
    'applicants': applicants,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
