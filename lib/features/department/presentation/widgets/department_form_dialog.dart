import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../domain/entities/department_entity.dart';
import '../providers/department_provider.dart';

class DepartmentFormDialog extends ConsumerStatefulWidget {
  final DepartmentEntity? department;

  const DepartmentFormDialog({super.key, this.department});

  @override
  ConsumerState<DepartmentFormDialog> createState() =>
      _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends ConsumerState<DepartmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  bool get _isEditing => widget.department != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.department?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(departmentActionProvider.notifier);
    if (_isEditing) {
      notifier.updateDepartment(widget.department!.id, _nameController.text);
    } else {
      notifier.addDepartment(_nameController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(departmentActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(departmentActionProvider, (prev, next) {
      if (next is AsyncData) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Department updated successfully!'
                  : 'Department created successfully!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Department' : 'Add Department',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _nameController,
                hintText: 'Department Name',
                prefixIcon: Icons.business_rounded,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Department name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: _isEditing ? 'Save Changes' : 'Create Department',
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
}
