import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../department/presentation/providers/department_provider.dart';
import '../providers/admin_employee_provider.dart';

class EmployeeFormDialog extends ConsumerStatefulWidget {
  final UserEntity? employeeToEdit;

  const EmployeeFormDialog({super.key, this.employeeToEdit});

  @override
  ConsumerState<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends ConsumerState<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _departmentController;
  late TextEditingController _designationController;

  String _selectedRole = 'employee';

  bool get _isEditing => widget.employeeToEdit != null;

  @override
  void initState() {
    super.initState();
    final e = widget.employeeToEdit;
    _nameController = TextEditingController(text: e?.displayName ?? '');
    _emailController = TextEditingController(text: e?.email ?? '');
    _passwordController = TextEditingController();
    _departmentController = TextEditingController(text: e?.department ?? '');
    _designationController = TextEditingController(text: e?.designation ?? '');
    if (e != null) {
      _selectedRole = e.role;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _departmentController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(employeeActionProvider.notifier);

    if (_isEditing) {
      notifier.updateEmployee(
        uid: widget.employeeToEdit!.uid,
        displayName: _nameController.text,
        role: _selectedRole,
        department: _departmentController.text,
        designation: _designationController.text,
      );
    } else {
      notifier.addEmployee(
        email: _emailController.text,
        password: _passwordController.text,
        displayName: _nameController.text,
        role: _selectedRole,
        department: _departmentController.text,
        designation: _designationController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(employeeActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(employeeActionProvider, (prev, next) {
      if (next is AsyncData) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Employee updated successfully!'
                  : 'Employee created successfully!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Employee' : 'Add Employee',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Name
              AppTextField(
                controller: _nameController,
                hintText: 'Full Name',
                prefixIcon: Icons.person_rounded,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email (readonly if editing since Firebase auth binds it)
              AppTextField(
                controller: _emailController,
                hintText: 'Email Address',
                prefixIcon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isEditing,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Email is required';
                  }
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRegex.hasMatch(val)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password (only when adding)
              if (!_isEditing) ...[
                AppTextField(
                  controller: _passwordController,
                  hintText: 'Temporary Password',
                  prefixIcon: Icons.lock_rounded,
                  obscureText: true,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Password is required';
                    }
                    if (val.length < 6) {
                      return 'Must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Role Dropdown
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRole,
                    dropdownColor: AppColors.card,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textTertiary,
                    ),
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: 'employee',
                        child: Text(
                          'Employee',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'manager',
                        child: Text(
                          'Manager',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'admin',
                        child: Text(
                          'Admin',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedRole = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Department — sourced from the Departments collection when
              // available, with a free-text fallback before any exist.
              _buildDepartmentField(),
              const SizedBox(height: 16),

              // Designation
              AppTextField(
                controller: _designationController,
                hintText: 'Designation (e.g. Senior Developer)',
                prefixIcon: Icons.badge_rounded,
              ),
              const SizedBox(height: 32),

              GradientButton(
                label: _isEditing ? 'Save Changes' : 'Create Employee',
                onPressed: isLoading ? null : _submit,
                isLoading: isLoading,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentField() {
    return ref
        .watch(allDepartmentsProvider)
        .when(
          data: (departments) {
            final names = departments.map((d) => d.name).toList();
            if (names.isEmpty) return _departmentTextField();

            final current = _departmentController.text.trim();
            // Preserve an existing custom value that isn't in the list.
            final options = <String>{
              if (current.isNotEmpty) current,
              ...names,
            }.toList();

            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.business_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: current.isEmpty ? null : current,
                        hint: const Text(
                          'Select Department',
                          style: TextStyle(color: AppColors.textTertiary),
                        ),
                        dropdownColor: AppColors.card,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textTertiary,
                        ),
                        isExpanded: true,
                        items: [
                          for (final name in options)
                            DropdownMenuItem(
                              value: name,
                              child: Text(
                                name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _departmentController.text = val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: _departmentTextField,
          error: (_, _) => _departmentTextField(),
        );
  }

  Widget _departmentTextField() {
    return AppTextField(
      controller: _departmentController,
      hintText: 'Department (e.g. Engineering)',
      prefixIcon: Icons.business_rounded,
    );
  }
}
