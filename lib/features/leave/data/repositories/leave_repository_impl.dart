import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final FirebaseFirestore _firestore;

  LeaveRepositoryImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.leaveCollection);

  @override
  Future<LeaveRequest> applyLeave({
    required String userId,
    required String userName,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    // Normalize to date-only so day counts and overlap checks are correct
    // regardless of the time-of-day carried by the picker.
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    if (end.isBefore(start)) {
      throw Exception('End date cannot be before start date.');
    }

    // Reject requests that overlap an existing pending/approved request so the
    // same days can't be double-booked (and double-approved).
    final existing = await _collection.where('userId', isEqualTo: userId).get();
    final overlaps = existing.docs
        .map(LeaveModel.fromFirestore)
        .where((l) => l.status != 'rejected')
        .any((l) {
          final lStart = DateTime(
            l.startDate.year,
            l.startDate.month,
            l.startDate.day,
          );
          final lEnd = DateTime(l.endDate.year, l.endDate.month, l.endDate.day);
          return !start.isAfter(lEnd) && !end.isBefore(lStart);
        });
    if (overlaps) {
      throw Exception(
        'You already have a leave request that overlaps these dates.',
      );
    }

    final model = LeaveModel(
      id: '',
      userId: userId,
      userName: userName,
      type: type,
      startDate: start,
      endDate: end,
      reason: reason,
      createdAt: DateTime.now(),
    );

    final docRef = await _collection.add(model.toFirestore());
    final doc = await docRef.get();
    return LeaveModel.fromFirestore(doc);
  }

  @override
  Future<List<LeaveRequest>> getUserLeaves(String userId) async {
    final snapshot = await _collection.where('userId', isEqualTo: userId).get();
    final list = snapshot.docs.map(LeaveModel.fromFirestore).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<LeaveRequest>> getPendingLeaves() async {
    final snapshot = await _collection
        .where('status', isEqualTo: 'pending')
        .get();
    final list = snapshot.docs.map(LeaveModel.fromFirestore).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> approveLeave(String leaveId, String approvedBy) async {
    await _decide(leaveId, {
      'status': 'approved',
      'approvedBy': approvedBy,
      'decidedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> rejectLeave(String leaveId, String reason) async {
    await _decide(leaveId, {
      'status': 'rejected',
      'rejectionReason': reason,
      'decidedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Applies an approve/reject decision transactionally, only when the request
  /// is still 'pending', so a decision can't be silently overwritten or applied
  /// twice (e.g. approving an already-rejected request).
  Future<void> _decide(String leaveId, Map<String, dynamic> changes) async {
    await _firestore.runTransaction((tx) async {
      final ref = _collection.doc(leaveId);
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw Exception('This leave request no longer exists.');
      }
      final current = LeaveModel.fromFirestore(snap);
      if (current.status != 'pending') {
        throw Exception('This request has already been ${current.status}.');
      }
      tx.update(ref, changes);
    });
  }

  @override
  Stream<List<LeaveRequest>> watchUserLeaves(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs.map(LeaveModel.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
