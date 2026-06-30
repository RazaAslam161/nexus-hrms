import 'package:cloud_firestore/cloud_firestore.dart';

/// Mirrors the web app's announcement model (title/content/audience/published
/// + read receipts).
class AnnouncementEntity {
  final String id;
  final String title;
  final String content;
  final String audience; // 'all' | 'department'
  final String? department;
  final bool published;
  final String authorName;
  final DateTime createdAt;
  final List<String> readBy;

  const AnnouncementEntity({
    required this.id,
    required this.title,
    required this.content,
    this.audience = 'all',
    this.department,
    this.published = true,
    this.authorName = '',
    required this.createdAt,
    this.readBy = const [],
  });

  bool isReadBy(String uid) => readBy.contains(uid);

  factory AnnouncementEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AnnouncementEntity(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled',
      content: data['content'] as String? ?? '',
      audience: data['audience'] as String? ?? 'all',
      department: data['department'] as String?,
      published: data['published'] as bool? ?? true,
      authorName: data['authorName'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      readBy:
          (data['readBy'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'title': title.trim(),
    'content': content.trim(),
    'audience': audience,
    'department': department,
    'published': published,
    'authorName': authorName,
    'createdAt': Timestamp.fromDate(createdAt),
    'readBy': readBy,
  };
}
