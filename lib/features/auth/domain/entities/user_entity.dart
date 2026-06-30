import '../../../../core/rbac/rbac.dart';

/// Core user entity for the domain layer.
/// Mirrors the web app's `User` type (role + permissions + name parts).
class UserEntity {
  final String uid;
  final String email;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? photoUrl;
  final String role; // superAdmin | admin | manager | employee | recruiter
  final List<String> permissions;
  final String? department;
  final String? departmentId;
  final String? designation;
  final String? phoneNumber;
  final DateTime createdAt;
  final bool isActive;
  final String? fcmToken;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.photoUrl,
    this.role = 'employee',
    this.permissions = const [],
    this.department,
    this.departmentId,
    this.designation,
    this.phoneNumber,
    required this.createdAt,
    this.isActive = true,
    this.fcmToken,
  });

  /// Returns initials from the display name (e.g., "John Doe" → "JD").
  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  // ── RBAC ──
  AppRole get appRole => appRoleFromString(role);

  /// Effective permissions = role defaults ∪ any explicitly stored permissions.
  Set<String> get effectivePerms => effectivePermissions(appRole, permissions);

  bool can(String permission) => effectivePerms.contains(permission);

  bool get isSuperAdmin => appRole == AppRole.superAdmin;
  bool get isAdmin => appRole == AppRole.admin;
  bool get isManager => appRole == AppRole.manager;
  bool get isRecruiter => appRole == AppRole.recruiter;
  bool get isEmployee => appRole == AppRole.employee;

  /// Anyone who runs HR-style management screens.
  bool get isPrivileged => isSuperAdmin || isAdmin;

  UserEntity copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? firstName,
    String? lastName,
    String? photoUrl,
    String? role,
    List<String>? permissions,
    String? department,
    String? departmentId,
    String? designation,
    String? phoneNumber,
    DateTime? createdAt,
    bool? isActive,
    String? fcmToken,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      department: department ?? this.department,
      departmentId: departmentId ?? this.departmentId,
      designation: designation ?? this.designation,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserEntity &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          role == other.role;

  @override
  int get hashCode => Object.hash(uid, role);
}
