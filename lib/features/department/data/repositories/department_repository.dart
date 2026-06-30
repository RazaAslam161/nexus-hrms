import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/department_catalog.dart';
import '../../domain/entities/department_entity.dart';

class DepartmentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _departmentsRef =>
      _firestore.collection('departments');

  /// Streams all departments, deduped by name (prefers stable catalog doc ids).
  Stream<List<DepartmentEntity>> watchDepartments() {
    return _departmentsRef.snapshots().map((snapshot) {
      final all = snapshot.docs.map(DepartmentEntity.fromFirestore).toList();

      final byName = <String, DepartmentEntity>{};
      for (final dept in all) {
        final canonicalId = DepartmentCatalog.docIdFor(dept.name);
        final existing = byName[dept.name];
        if (existing == null || dept.id == canonicalId) {
          byName[dept.name] = dept;
        }
      }

      final list = byName.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  /// Creates a department if a department with the exact name doesn't exist
  Future<void> createDepartment(String name) async {
    final trimmedName = name.trim();

    final query = await _departmentsRef
        .where('name', isEqualTo: trimmedName)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      throw Exception(
        'A department with the name "$trimmedName" already exists.',
      );
    }

    final id = DepartmentCatalog.docIdFor(trimmedName);
    final newDept = DepartmentEntity(
      id: id,
      name: trimmedName,
      createdAt: DateTime.now(),
    );

    await _departmentsRef.doc(id).set(newDept.toFirestore());
  }

  /// Updates a department name if the new name isn't a duplicate
  Future<void> updateDepartment(String id, String newName) async {
    final trimmedName = newName.trim();

    final query = await _departmentsRef
        .where('name', isEqualTo: trimmedName)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty && query.docs.first.id != id) {
      throw Exception(
        'A department with the name "$trimmedName" already exists.',
      );
    }

    await _departmentsRef.doc(id).update({'name': trimmedName});
  }

  /// Permanently deletes a department
  Future<void> deleteDepartment(String id) async {
    await _departmentsRef.doc(id).delete();
  }
}
