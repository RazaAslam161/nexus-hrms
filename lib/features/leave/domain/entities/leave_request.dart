import 'package:cloud_firestore/cloud_firestore.dart';

/// Domain entity for a leave request.
class LeaveRequest {
  final String id;
  final String userId;
  final String userName;
  final String type; // 'casual', 'sick', 'annual', 'wfh'
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // 'pending', 'approved', 'rejected'
  final String? approvedBy;
  final DateTime createdAt;
  final String? rejectionReason;

  const LeaveRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.status = 'pending',
    this.approvedBy,
    required this.createdAt,
    this.rejectionReason,
  });

  int get totalDays => endDate.difference(startDate).inDays + 1;
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get typeLabel {
    switch (type) {
      case 'casual':
        return 'Casual Leave';
      case 'sick':
        return 'Sick Leave';
      case 'annual':
        return 'Annual Leave';
      case 'wfh':
        return 'Work From Home';
      default:
        return type;
    }
  }
}

/// Data model with Firestore serialization.
class LeaveModel extends LeaveRequest {
  const LeaveModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.type,
    required super.startDate,
    required super.endDate,
    required super.reason,
    super.status,
    super.approvedBy,
    required super.createdAt,
    super.rejectionReason,
  });

  factory LeaveModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaveModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      type: data['type'] as String? ?? 'casual',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reason: data['reason'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      approvedBy: data['approvedBy'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'type': type,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': status,
      'approvedBy': approvedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'rejectionReason': rejectionReason,
    };
  }
}
