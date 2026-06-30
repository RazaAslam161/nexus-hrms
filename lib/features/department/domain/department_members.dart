import '../../auth/domain/entities/user_entity.dart';
import 'entities/department_entity.dart';

/// Returns whether [employee] belongs to [department] (by doc id or name).
bool employeeBelongsToDepartment(
  UserEntity employee,
  DepartmentEntity department,
) {
  if (!employee.isActive) return false;
  if (employee.departmentId != null &&
      employee.departmentId!.isNotEmpty &&
      employee.departmentId == department.id) {
    return true;
  }
  return (employee.department ?? '').toLowerCase() ==
      department.name.toLowerCase();
}

/// Active employees assigned to [department].
List<UserEntity> employeesInDepartment(
  List<UserEntity> all,
  DepartmentEntity department,
) {
  return all.where((e) => employeeBelongsToDepartment(e, department)).toList();
}
