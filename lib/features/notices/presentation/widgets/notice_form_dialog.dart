import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../domain/entities/notice_entity.dart';
import '../providers/notice_provider.dart';

class NoticeFormDialog extends ConsumerStatefulWidget {
  final NoticeEntity? notice;

  const NoticeFormDialog({super.key, this.notice});

  @override
  ConsumerState<NoticeFormDialog> createState() => _NoticeFormDialogState();
}

class _NoticeFormDialogState extends ConsumerState<NoticeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  bool get _isEditing => widget.notice != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.notice?.title ?? '');
    _descController = TextEditingController(
      text: widget.notice?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(noticeActionProvider.notifier);
    if (_isEditing) {
      notifier.updateNotice(
        widget.notice!.id,
        _titleController.text,
        _descController.text,
      );
    } else {
      notifier.addNotice(_titleController.text, _descController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(noticeActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(noticeActionProvider, (prev, next) {
      if (next is AsyncData) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Notice updated successfully!'
                  : 'Notice created successfully!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${next.error}'),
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
                _isEditing ? 'Edit Notice' : 'Create Notice',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _titleController,
                hintText: 'Notice Title',
                prefixIcon: Icons.title_rounded,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descController,
                hintText: 'Description',
                maxLines: 4,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: _isEditing ? 'Save Changes' : 'Publish Notice',
                onPressed: isLoading ? null : _submit,
                isLoading: isLoading,
                icon: Icons.campaign_rounded,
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
