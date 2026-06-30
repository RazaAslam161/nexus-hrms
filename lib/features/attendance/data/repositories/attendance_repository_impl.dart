import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepositoryImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.attendanceCollection);

  /// Generates a normalized document ID based on userId and date: "userId_2026-06-19"
  /// This inherently prevents duplicate entries per day.
  String _docId(String userId, DateTime date) {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return '${userId}_$dateStr';
  }

  @override
  Future<AttendanceRecord> clockIn(String userId) async {
    final now = DateTime.now();
    final docId = _docId(userId, now);
    final normalizedDate = DateTime(now.year, now.month, now.day);

    // Prevent duplicate writes via transaction to handle edge cases
    return await _firestore.runTransaction((transaction) async {
      final docRef = _collection.doc(docId);
      final snapshot = await transaction.get(docRef);

      if (snapshot.exists) {
        throw Exception('Attendance already marked for today');
      }

      final data = {
        'userId': userId,
        'date': Timestamp.fromDate(normalizedDate),
        'checkInTime': Timestamp.fromDate(now),
        'status': 'present',
      };

      transaction.set(docRef, data);

      return AttendanceRecord(
        id: docId,
        userId: userId,
        date: normalizedDate,
        checkInTime: now,
      );
    });
  }

  @override
  Future<AttendanceRecord> clockOut(String userId) async {
    final now = DateTime.now();
    final docId = _docId(userId, now);
    final docRef = _collection.doc(docId);

    return await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception('You have not clocked in today');
      }
      final record = AttendanceModel.fromFirestore(snapshot);
      if (record.checkOutTime != null) {
        throw Exception('You have already signed out today');
      }
      transaction.update(docRef, {'checkOutTime': Timestamp.fromDate(now)});
      return record.copyWith(checkOutTime: now);
    });
  }

  @override
  Future<AttendanceRecord?> getTodayRecord(String userId) async {
    final today = DateTime.now();
    final docId = _docId(userId, today);
    final doc = await _collection.doc(docId).get();

    if (!doc.exists) return null;
    return AttendanceModel.fromFirestore(doc);
  }

  @override
  Future<List<AttendanceRecord>> getHistory({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Query by user only (single-field, auto-indexed), then filter the date
    // range + sort client-side so we don't need a composite index.
    final snapshot = await _collection.where('userId', isEqualTo: userId).get();

    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = endDate;
    final list = snapshot.docs
        .map(AttendanceModel.fromFirestore)
        .where(
          (r) =>
              !r.date.isBefore(start) &&
              !r.date.isAfter(end.add(const Duration(days: 1))),
        )
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<List<AttendanceRecord>> getByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _collection
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    return snapshot.docs.map(AttendanceModel.fromFirestore).toList();
  }

  @override
  Stream<AttendanceRecord?> watchTodayRecord(String userId) {
    final today = DateTime.now();
    final docId = _docId(userId, today);

    return _collection.doc(docId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AttendanceModel.fromFirestore(doc);
    });
  }

  @override
  Stream<List<AttendanceRecord>> watchByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _collection
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(AttendanceModel.fromFirestore).toList(),
        );
  }
}
