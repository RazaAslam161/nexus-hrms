import '../entities/leave_request.dart';

/// Abstract contract for leave operations.
abstract class LeaveRepository {
  /// Submit a new leave request.
  Future<LeaveRequest> applyLeave({
    required String userId,
    required String userName,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  });

  /// Get leave requests for a user.
  Future<List<LeaveRequest>> getUserLeaves(String userId);

  /// Get all pending leave requests (admin).
  Future<List<LeaveRequest>> getPendingLeaves();

  /// Approve a leave request.
  Future<void> approveLeave(String leaveId, String approvedBy);

  /// Reject a leave request.
  Future<void> rejectLeave(String leaveId, String reason);

  /// Stream user's leave requests.
  Stream<List<LeaveRequest>> watchUserLeaves(String userId);
}
