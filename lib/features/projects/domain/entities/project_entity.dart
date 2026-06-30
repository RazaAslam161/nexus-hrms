import 'package:cloud_firestore/cloud_firestore.dart';

/// A delivery project shown on the Kanban board. Mirrors the web app's
/// project model (name/client/status/progress/team), stored in Firestore.
class ProjectEntity {
  final String id;
  final String name;
  final String client;
  final String department;
  final String description;
  final String status; // planning | active | onHold | completed
  final String priority; // low | medium | high
  final int progress; // 0..100
  final String lead;
  final List<String> team;
  final List<String> tags;
  final double budget;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime createdAt;

  const ProjectEntity({
    required this.id,
    required this.name,
    this.client = '',
    this.department = '',
    this.description = '',
    this.status = 'planning',
    this.priority = 'medium',
    this.progress = 0,
    this.lead = '',
    this.team = const [],
    this.tags = const [],
    this.budget = 0,
    this.startDate,
    this.dueDate,
    required this.createdAt,
  });

  factory ProjectEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectEntity(
      id: doc.id,
      name: data['name'] as String? ?? 'Untitled project',
      client: data['client'] as String? ?? '',
      department: data['department'] as String? ?? '',
      description: data['description'] as String? ?? '',
      status: data['status'] as String? ?? 'planning',
      priority: data['priority'] as String? ?? 'medium',
      progress: (data['progress'] as num?)?.toInt() ?? 0,
      lead: data['lead'] as String? ?? '',
      team:
          (data['team'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      tags:
          (data['tags'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      budget: (data['budget'] as num?)?.toDouble() ?? 0,
      startDate: (data['startDate'] as Timestamp?)?.toDate(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
    'name': name.trim(),
    'client': client.trim(),
    'department': department.trim(),
    'description': description.trim(),
    'status': status,
    'priority': priority,
    'progress': progress,
    'lead': lead,
    'team': team,
    'tags': tags,
    'budget': budget,
    'startDate': startDate == null ? null : Timestamp.fromDate(startDate!),
    'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate!),
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

/// Ordered Kanban columns + display metadata for a project status.
const List<String> kProjectStatuses = [
  'planning',
  'active',
  'onHold',
  'completed',
];

String projectStatusLabel(String status) {
  switch (status) {
    case 'active':
      return 'In Progress';
    case 'onHold':
      return 'On Hold';
    case 'completed':
      return 'Completed';
    default:
      return 'Planning';
  }
}
