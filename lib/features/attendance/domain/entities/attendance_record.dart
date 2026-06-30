import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';

/// Domain entity for an attendance record.
class AttendanceRecord {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String status; // 'present'

  const AttendanceRecord({
    required this.id,
    required this.userId,
    required this.date,
    required this.checkInTime,
    this.checkOutTime,
    this.status = 'present',
  });

  bool get isMarked => true;

  /// Whether the employee has signed out for the day.
  bool get isSignedOut => checkOutTime != null;

  /// `true` when the check-in happened after the company start time + grace.
  bool get isLate {
    final cutoff = DateTime(
      checkInTime.year,
      checkInTime.month,
      checkInTime.day,
      AppConstants.workStartHour,
    ).add(const Duration(minutes: AppConstants.lateGraceMinutes));
    return checkInTime.isAfter(cutoff);
  }

  /// Minutes worked so far (or until sign-out).
  int get workedMinutes =>
      (checkOutTime ?? DateTime.now()).difference(checkInTime).inMinutes;

  AttendanceRecord copyWith({
    String? id,
    String? userId,
    DateTime? date,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
    );
  }
}

/// Data model with Firestore serialization.
class AttendanceModel extends AttendanceRecord {
  const AttendanceModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.checkInTime,
    super.checkOutTime,
    super.status,
  });

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkInTime:
          (data['checkInTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkOutTime: (data['checkOutTime'] as Timestamp?)?.toDate(),
      status: data['status'] as String? ?? 'present',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'checkInTime': Timestamp.fromDate(checkInTime),
      if (checkOutTime != null)
        'checkOutTime': Timestamp.fromDate(checkOutTime!),
      'status': status,
    };
  }
}
