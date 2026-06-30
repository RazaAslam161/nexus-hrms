import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/employee.dart';

// ── Repository Provider ──
final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  return EmployeeRepository(firestore: ref.watch(firestoreProvider));
});

// ── All Employees Provider ──
final employeesProvider = StreamProvider<List<Employee>>((ref) {
  final repo = ref.watch(employeeRepositoryProvider);
  return repo.watchAllEmployees();
});

// ── Search Query Provider (Riverpod 3.x) ──
final employeeSearchQueryProvider =
    NotifierProvider<EmployeeSearchQuery, String>(EmployeeSearchQuery.new);

class EmployeeSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) {
    state = query;
  }
}

// ── Filtered Employees Provider ──
final filteredEmployeesProvider = Provider<AsyncValue<List<Employee>>>((ref) {
  final query = ref.watch(employeeSearchQueryProvider).toLowerCase();
  final employees = ref.watch(employeesProvider);

  return employees.whenData((list) {
    if (query.isEmpty) return list;
    return list.where((e) {
      return e.displayName.toLowerCase().contains(query) ||
          e.email.toLowerCase().contains(query) ||
          (e.department?.toLowerCase().contains(query) ?? false) ||
          (e.designation?.toLowerCase().contains(query) ?? false);
    }).toList();
  });
});

/// Employee repository with Firestore operations.
class EmployeeRepository {
  final FirebaseFirestore _firestore;

  EmployeeRepository({required this._firestore});

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.usersCollection);

  /// Stream all active employees. Sorted client-side (newest first) so we
  /// don't depend on a composite `isActive + createdAt` index.
  Stream<List<Employee>> watchAllEmployees() {
    return _collection.where('isActive', isEqualTo: true).snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs.map(EmployeeModel.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Get a single employee by ID.
  Future<Employee?> getEmployee(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return EmployeeModel.fromFirestore(doc);
  }
}
