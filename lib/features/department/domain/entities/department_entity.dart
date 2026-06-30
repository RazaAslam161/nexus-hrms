import 'package:cloud_firestore/cloud_firestore.dart';

class DepartmentEntity {
  final String id;
  final String name;
  final DateTime createdAt;
  final String? managerId;
  final String? managerName;
  final int headCount;
  final Map<String, int> roleBreakdown;

  const DepartmentEntity({
    required this.id,
    required this.name,
    required this.createdAt,
    this.managerId,
    this.managerName,
    this.headCount = 0,
    this.roleBreakdown = const {},
  });

  factory DepartmentEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawRoles = data['roleBreakdown'];
    final roles = <String, int>{};
    if (rawRoles is Map) {
      rawRoles.forEach((key, value) {
        if (value is num) roles[key.toString()] = value.toInt();
      });
    }
    return DepartmentEntity(
      id: doc.id,
      name: data['name'] as String? ?? 'Unnamed',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      managerId: data['managerId'] as String?,
      managerName: data['managerName'] as String?,
      headCount: (data['headCount'] as num?)?.toInt() ?? 0,
      roleBreakdown: roles,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
      if (managerId != null) 'managerId': managerId,
      if (managerName != null) 'managerName': managerName,
      'headCount': headCount,
      if (roleBreakdown.isNotEmpty) 'roleBreakdown': roleBreakdown,
    };
  }
}
