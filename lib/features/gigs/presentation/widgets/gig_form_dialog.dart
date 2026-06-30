import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../domain/entities/gig_entity.dart';
import '../providers/gig_provider.dart';

class GigFormDialog extends ConsumerStatefulWidget {
  final GigEntity? gig;
  const GigFormDialog({super.key, this.gig});

  @override
  ConsumerState<GigFormDialog> createState() => _GigFormDialogState();
}

class _GigFormDialogState extends ConsumerState<GigFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late String _status;

  bool get _isEditing => widget.gig != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.gig?.title ?? '');
    _desc = TextEditingController(text: widget.gig?.description ?? '');
    _status = widget.gig?.status ?? 'open';
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final n = ref.read(gigActionProvider.notifier);
    if (_isEditing) {
      n.edit(
        id: widget.gig!.id,
        title: _title.text,
        description: _desc.text,
        status: _status,
      );
    } else {
      n.add(title: _title.text, description: _desc.text, status: _status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(gigActionProvider) is AsyncLoading;

    ref.listen<AsyncValue<void>>(gigActionProvider, (prev, next) {
      if (next is AsyncData && prev is AsyncLoading) {
        Navigator.of(context).pop();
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
                  _isEditing ? 'Edit gig' : 'Post an internal gig',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _title,
                  hintText: 'Gig title',
                  prefixIcon: Icons.bolt_rounded,
                  validator: (v) => v == null || v.trim().length < 3
                      ? 'Title too short'
                      : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _desc,
                  hintText: 'Describe the side project or collaboration',
                  maxLines: 4,
                  validator: (v) => v == null || v.trim().length < 10
                      ? 'Description too short'
                      : null,
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Status',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in const [
                      'open',
                      'inProgress',
                      'completed',
                      'closed',
                    ])
                      ChoiceChip(
                        label: Text(_statusLabel(s)),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = s),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                GradientButton(
                  label: _isEditing ? 'Save changes' : 'Create gig',
                  icon: Icons.bolt_rounded,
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

  String _statusLabel(String s) {
    switch (s) {
      case 'inProgress':
        return 'In progress';
      case 'completed':
        return 'Completed';
      case 'closed':
        return 'Closed';
      default:
        return 'Open';
    }
  }
}
