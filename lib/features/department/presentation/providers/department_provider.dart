import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/department_repository.dart';
import '../../domain/entities/department_entity.dart';

final departmentRepositoryProvider = Provider<DepartmentRepository>((ref) {
  return DepartmentRepository();
});

// Stream of all departments
final allDepartmentsProvider = StreamProvider<List<DepartmentEntity>>((ref) {
  return ref.watch(departmentRepositoryProvider).watchDepartments();
});

// Action provider for CRUD
final departmentActionProvider =
    NotifierProvider<DepartmentActionNotifier, AsyncValue<void>>(
      DepartmentActionNotifier.new,
    );

class DepartmentActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> addDepartment(String name) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(departmentRepositoryProvider).createDepartment(name);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateDepartment(String id, String newName) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(departmentRepositoryProvider)
          .updateDepartment(id, newName);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteDepartment(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(departmentRepositoryProvider).deleteDepartment(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
