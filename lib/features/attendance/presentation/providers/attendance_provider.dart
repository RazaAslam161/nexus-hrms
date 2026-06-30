import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';

// ── Repository Provider ──
final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(firestore: ref.watch(firestoreProvider));
});

// ── Today's Record Provider (real-time) ──
final todayAttendanceProvider = StreamProvider<AttendanceRecord?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  final repo = ref.watch(attendanceRepositoryProvider);
  return repo.watchTodayRecord(user.uid);
});

// ── Attendance Action Provider ──
final attendanceActionProvider =
    NotifierProvider<AttendanceActionNotifier, AsyncValue<void>>(
      AttendanceActionNotifier.new,
    );

class AttendanceActionNotifier extends Notifier<AsyncValue<void>> {
  late final AttendanceRepository _repository;

  @override
  AsyncValue<void> build() {
    _repository = ref.watch(attendanceRepositoryProvider);
    return const AsyncValue.data(null);
  }

  Future<void> clockIn(String userId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.clockIn(userId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> clockOut(String userId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.clockOut(userId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// ── History Provider ──
final attendanceHistoryProvider =
    FutureProvider.family<
      List<AttendanceRecord>,
      ({String userId, DateTime start, DateTime end})
    >((ref, params) async {
      final repo = ref.watch(attendanceRepositoryProvider);
      return repo.getHistory(
        userId: params.userId,
        startDate: params.start,
        endDate: params.end,
      );
    });

// ── Today's All Attendances (Admin) ──
final todayAllAttendancesProvider = FutureProvider<List<AttendanceRecord>>((
  ref,
) {
  final repo = ref.watch(attendanceRepositoryProvider);
  return repo.getByDate(DateTime.now());
});

// ── Today's All Attendances, real-time (Admin monitor) ──
final todayAttendanceStreamProvider = StreamProvider<List<AttendanceRecord>>((
  ref,
) {
  final repo = ref.watch(attendanceRepositoryProvider);
  return repo.watchByDate(DateTime.now());
});
