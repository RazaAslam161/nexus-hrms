import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../domain/entities/announcement_entity.dart';
import '../providers/announcement_provider.dart';

class AnnouncementFormDialog extends ConsumerStatefulWidget {
  final AnnouncementEntity? announcement;

  const AnnouncementFormDialog({super.key, this.announcement});

  @override
  ConsumerState<AnnouncementFormDialog> createState() =>
      _AnnouncementFormDialogState();
}

class _AnnouncementFormDialogState
    extends ConsumerState<AnnouncementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _deptController;
  late String _audience;
  late bool _published;

  bool get _isEditing => widget.announcement != null;

  @override
  void initState() {
    super.initState();
    final a = widget.announcement;
    _titleController = TextEditingController(text: a?.title ?? '');
    _contentController = TextEditingController(text: a?.content ?? '');
    _deptController = TextEditingController(text: a?.department ?? '');
    _audience = a?.audience ?? 'all';
    _published = a?.published ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(announcementActionProvider.notifier);
    final dept = _audience == 'department' ? _deptController.text.trim() : null;
    if (_isEditing) {
      notifier.edit(
        id: widget.announcement!.id,
        title: _titleController.text,
        content: _contentController.text,
        audience: _audience,
        department: dept,
        published: _published,
      );
    } else {
      notifier.add(
        title: _titleController.text,
        content: _contentController.text,
        audience: _audience,
        department: dept,
        published: _published,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(announcementActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(announcementActionProvider, (prev, next) {
      if (next is AsyncData && prev is AsyncLoading) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Announcement updated' : 'Announcement published',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${next.error}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Dialog(
      backgroundColor: AppColors.card,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEditing ? 'Edit announcement' : 'Broadcast announcement',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _titleController,
                  hintText: 'Title',
                  prefixIcon: Icons.title_rounded,
                  validator: (v) => v == null || v.trim().length < 3
                      ? 'Title is too short'
                      : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _contentController,
                  hintText: 'Write the announcement...',
                  maxLines: 5,
                  validator: (v) => v == null || v.trim().length < 10
                      ? 'Message is too short'
                      : null,
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Audience',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'all',
                      label: Text('Everyone'),
                      icon: Icon(Icons.public_rounded),
                    ),
                    ButtonSegment(
                      value: 'department',
                      label: Text('Department'),
                      icon: Icon(Icons.apartment_rounded),
                    ),
                  ],
                  selected: {_audience},
                  onSelectionChanged: (s) =>
                      setState(() => _audience = s.first),
                ),
                if (_audience == 'department') ...[
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _deptController,
                    hintText: 'Department name',
                    prefixIcon: Icons.apartment_rounded,
                    validator: (v) =>
                        _audience == 'department' &&
                            (v == null || v.trim().isEmpty)
                        ? 'Department is required'
                        : null,
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _published,
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Published',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    _published ? 'Visible to the audience' : 'Saved as draft',
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                  onChanged: (v) => setState(() => _published = v),
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: _isEditing ? 'Save changes' : 'Publish',
                  icon: Icons.campaign_rounded,
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
