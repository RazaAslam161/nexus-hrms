import 'package:cloud_firestore/cloud_firestore.dart';

/// A published job opening (Careers page + ATS source).
class JobEntity {
  final String id;
  final String title;
  final String department;
  final String location;
  final String type; // Full-time | Contract | Internship | Remote
  final String status; // open | closed
  final String description;
  final int openings;
  final DateTime postedAt;

  const JobEntity({
    required this.id,
    required this.title,
    this.department = '',
    this.location = '',
    this.type = 'Full-time',
    this.status = 'open',
    this.description = '',
    this.openings = 1,
    required this.postedAt,
  });

  factory JobEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JobEntity(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled role',
      department: data['department'] as String? ?? '',
      location: data['location'] as String? ?? '',
      type: data['type'] as String? ?? 'Full-time',
      status: data['status'] as String? ?? 'open',
      description: data['description'] as String? ?? '',
      openings: (data['openings'] as num?)?.toInt() ?? 1,
      postedAt: (data['postedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'title': title,
    'department': department,
    'location': location,
    'type': type,
    'status': status,
    'description': description,
    'openings': openings,
    'postedAt': Timestamp.fromDate(postedAt),
  };
}

/// A candidate moving through the ATS pipeline.
class ApplicantEntity {
  final String id;
  final String name;
  final String jobTitle;
  final String
  stage; // Applied | Screening | Interview | Offer | Hired | Rejected
  final String email;
  final int rating; // 0..5
  final DateTime appliedAt;

  const ApplicantEntity({
    required this.id,
    required this.name,
    this.jobTitle = '',
    this.stage = 'Applied',
    this.email = '',
    this.rating = 0,
    required this.appliedAt,
  });

  factory ApplicantEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ApplicantEntity(
      id: doc.id,
      name: data['name'] as String? ?? 'Candidate',
      jobTitle: data['jobTitle'] as String? ?? '',
      stage: data['stage'] as String? ?? 'Applied',
      email: data['email'] as String? ?? '',
      rating: (data['rating'] as num?)?.toInt() ?? 0,
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'name': name,
    'jobTitle': jobTitle,
    'stage': stage,
    'email': email,
    'rating': rating,
    'appliedAt': Timestamp.fromDate(appliedAt),
  };
}

const List<String> kPipelineStages = [
  'Applied',
  'Screening',
  'Interview',
  'Offer',
  'Hired',
  'Rejected',
];
