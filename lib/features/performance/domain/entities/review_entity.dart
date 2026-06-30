import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewGoal {
  final String title;
  final int progress; // 0..100

  const ReviewGoal({required this.title, this.progress = 0});

  factory ReviewGoal.fromMap(Map<String, dynamic> map) => ReviewGoal(
    title: map['title'] as String? ?? '',
    progress: (map['progress'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toMap() => {'title': title, 'progress': progress};
}

/// A performance review cycle for one employee.
class ReviewEntity {
  final String id;
  final String employeeName;
  final String reviewerName;
  final String period; // e.g. "Q2 2026"
  final String status; // draft | inProgress | completed
  final double rating; // 0..5
  final List<ReviewGoal> goals;
  final String strengths;
  final String focus;
  final DateTime createdAt;

  const ReviewEntity({
    required this.id,
    required this.employeeName,
    this.reviewerName = '',
    this.period = '',
    this.status = 'inProgress',
    this.rating = 0,
    this.goals = const [],
    this.strengths = '',
    this.focus = '',
    required this.createdAt,
  });

  factory ReviewEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewEntity(
      id: doc.id,
      employeeName: data['employeeName'] as String? ?? 'Unknown',
      reviewerName: data['reviewerName'] as String? ?? '',
      period: data['period'] as String? ?? '',
      status: data['status'] as String? ?? 'inProgress',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      goals:
          (data['goals'] as List?)
              ?.map((e) => ReviewGoal.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      strengths: data['strengths'] as String? ?? '',
      focus: data['focus'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'employeeName': employeeName,
    'reviewerName': reviewerName,
    'period': period,
    'status': status,
    'rating': rating,
    'goals': goals.map((g) => g.toMap()).toList(),
    'strengths': strengths,
    'focus': focus,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
