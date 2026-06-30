import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

/// Data-layer model that extends [UserEntity] with serialization logic.
/// Handles conversion to/from Firestore documents.
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    required super.displayName,
    super.firstName,
    super.lastName,
    super.photoUrl,
    super.role,
    super.permissions,
    super.department,
    super.departmentId,
    super.designation,
    super.phoneNumber,
    super.fcmToken,
    required super.createdAt,
    super.isActive,
  });

  static String _resolveDisplayName(Map<String, dynamic> data) {
    final display = (data['displayName'] as String?)?.trim();
    if (display != null && display.isNotEmpty) return display;
    final first = (data['firstName'] as String?)?.trim() ?? '';
    final last = (data['lastName'] as String?)?.trim() ?? '';
    final combined = '$first $last'.trim();
    if (combined.isNotEmpty) return combined;
    final email = (data['email'] as String?)?.trim() ?? '';
    return email.isNotEmpty ? email.split('@').first : 'User';
  }

  static List<String> _resolvePermissions(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return const [];
  }

  /// Creates a [UserModel] from a Firestore document snapshot.
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: _resolveDisplayName(data),
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] as String? ?? 'employee',
      permissions: _resolvePermissions(data['permissions']),
      department: data['department'] as String?,
      departmentId: data['departmentId'] as String?,
      designation: data['designation'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
      fcmToken: data['fcmToken'] as String?,
    );
  }

  /// Creates a [UserModel] from a Map (e.g., from Firebase Auth + Firestore merge).
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: _resolveDisplayName(map),
      firstName: map['firstName'] as String?,
      lastName: map['lastName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      role: map['role'] as String? ?? 'employee',
      permissions: _resolvePermissions(map['permissions']),
      department: map['department'] as String?,
      departmentId: map['departmentId'] as String?,
      designation: map['designation'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  /// Converts to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
      'photoUrl': photoUrl,
      'role': role,
      'permissions': permissions,
      'department': department,
      'departmentId': departmentId,
      'designation': designation,
      'phoneNumber': phoneNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'fcmToken': fcmToken,
    };
  }

  /// Creates a [UserModel] from a [UserEntity].
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      email: entity.email,
      displayName: entity.displayName,
      firstName: entity.firstName,
      lastName: entity.lastName,
      photoUrl: entity.photoUrl,
      role: entity.role,
      permissions: entity.permissions,
      department: entity.department,
      departmentId: entity.departmentId,
      designation: entity.designation,
      phoneNumber: entity.phoneNumber,
      createdAt: entity.createdAt,
      isActive: entity.isActive,
    );
  }
}
