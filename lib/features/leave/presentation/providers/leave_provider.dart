import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/leave_repository_impl.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_repository.dart';

// ── Repository Provider ──
final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepositoryImpl(firestore: ref.watch(firestoreProvider));
});

// ── User's Leaves (real-time) ──
final userLeavesProvider = StreamProvider<List<LeaveRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final repo = ref.watch(leaveRepositoryProvider);
  return repo.watchUserLeaves(user.uid);
});

// ── Pending Leaves (admin) ──
final pendingLeavesProvider = FutureProvider<List<LeaveRequest>>((ref) {
  final repo = ref.watch(leaveRepositoryProvider);
  return repo.getPendingLeaves();
});

// ── Leave Action Provider (Riverpod 3.x Notifier) ──
final leaveActionProvider =
    NotifierProvider<LeaveActionNotifier, AsyncValue<void>>(
      LeaveActionNotifier.new,
    );

class LeaveActionNotifier extends Notifier<AsyncValue<void>> {
  late final LeaveRepository _repository;

  @override
  AsyncValue<void> build() {
    _repository = ref.watch(leaveRepositoryProvider);
    return const AsyncValue.data(null);
  }

  Future<bool> applyLeave({
    required String userId,
    required String userName,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.applyLeave(
        userId: userId,
        userName: userName,
        type: type,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> approveLeave(String leaveId, String approvedBy) async {
    state = const AsyncValue.loading();
    try {
      await _repository.approveLeave(leaveId, approvedBy);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> rejectLeave(String leaveId, String reason) async {
    state = const AsyncValue.loading();
    try {
      await _repository.rejectLeave(leaveId, reason);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
