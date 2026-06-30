import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../data/repositories/admin_employee_repository.dart';

// ── Repository Provider ──
final adminEmployeeRepositoryProvider = Provider<AdminEmployeeRepository>((
  ref,
) {
  return AdminEmployeeRepository();
});

// ── Stream Provider for all employees ──
final allEmployeesProvider = StreamProvider<List<UserEntity>>((ref) {
  return ref.watch(adminEmployeeRepositoryProvider).watchAllEmployees();
});

// ── Employee Action Notifier ──
final employeeActionProvider =
    NotifierProvider<EmployeeActionNotifier, AsyncValue<void>>(
      EmployeeActionNotifier.new,
    );

class EmployeeActionNotifier extends Notifier<AsyncValue<void>> {
  late final AdminEmployeeRepository _repository;

  @override
  AsyncValue<void> build() {
    _repository = ref.watch(adminEmployeeRepositoryProvider);
    return const AsyncValue.data(null);
  }

  Future<void> addEmployee({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String? department,
    String? designation,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.createEmployee(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
        department: department,
        designation: designation,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateEmployee({
    required String uid,
    required String displayName,
    required String role,
    String? department,
    String? designation,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateEmployee(
        uid: uid,
        displayName: displayName,
        role: role,
        department: department,
        designation: designation,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteEmployee(String uid) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteEmployee(uid);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
