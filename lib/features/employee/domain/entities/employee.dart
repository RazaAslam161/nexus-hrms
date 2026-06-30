import 'package:cloud_firestore/cloud_firestore.dart';

/// Domain entity for an employee profile.
class Employee {
  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String role;
  final String? department;
  final String? designation;
  final String? phoneNumber;
  final DateTime createdAt;
  final bool isActive;

  const Employee({
    required this.id,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.role = 'employee',
    this.department,
    this.designation,
    this.phoneNumber,
    required this.createdAt,
    this.isActive = true,
  });

  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }
}

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.displayName,
    required super.email,
    super.photoUrl,
    super.role,
    super.department,
    super.designation,
    super.phoneNumber,
    required super.createdAt,
    super.isActive,
  });

  factory EmployeeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmployeeModel(
      id: doc.id,
      displayName: data['displayName'] as String? ?? 'Unknown',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] as String? ?? 'employee',
      department: data['department'] as String?,
      designation: data['designation'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
    );
  }
}
