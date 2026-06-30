import '../entities/attendance_record.dart';

/// Abstract contract for attendance operations.
abstract class AttendanceRepository {
  /// Clock in for the current user.
  Future<AttendanceRecord> clockIn(String userId);

  /// Clock out the current user.
  Future<AttendanceRecord> clockOut(String userId);

  /// Get today's attendance record for a user.
  Future<AttendanceRecord?> getTodayRecord(String userId);

  /// Get attendance history for a user within a date range.
  Future<List<AttendanceRecord>> getHistory({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get all attendance records for a specific date (admin).
  Future<List<AttendanceRecord>> getByDate(DateTime date);

  /// Stream today's record for real-time updates.
  Stream<AttendanceRecord?> watchTodayRecord(String userId);

  /// Stream all attendance records for a date — used by the admin monitor for
  /// real-time, company-wide synchronization.
  Stream<List<AttendanceRecord>> watchByDate(DateTime date);
}
