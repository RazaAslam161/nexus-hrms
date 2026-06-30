import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/rbac/rbac.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/image_crop_dialog.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/profile_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _passFormKey = GlobalKey<FormState>();
  final _currentPass = TextEditingController();
  final _newPass = TextEditingController();
  bool _editingPass = false;

  @override
  void dispose() {
    _currentPass.dispose();
    _newPass.dispose();
    super.dispose();
  }

  void _savePassword() {
    if (!_passFormKey.currentState!.validate()) return;
    ref
        .read(profileActionProvider.notifier)
        .changePassword(_currentPass.text, _newPass.text);
  }

  /// Lets the user pick a source (gallery/camera) then crop and save a photo.
  Future<void> _changePhoto(UserEntity user) async {
    final hasPhoto = user.photoUrl != null && user.photoUrl!.isNotEmpty;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.secondary,
              ),
              title: const Text(
                'Choose from gallery',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.secondary,
              ),
              title: const Text(
                'Take a photo',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Remove photo',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (choice == null) return;
    if (choice == 'remove') {
      await ref.read(profileActionProvider.notifier).updatePhoto(null);
      return;
    }

    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        // Keep avatars small: they are stored inline (base64) on the user doc,
        // which has a 1 MB limit and is read on every profile load.
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final dataUrl = await showImageCropDialog(context, bytes);
      if (dataUrl == null) return;
      await ref.read(profileActionProvider.notifier).updatePhoto(dataUrl);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load image: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out of NEXUS HRMS?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveUser = ref.watch(myProfileStreamProvider).asData?.value;
    final user = liveUser ?? ref.watch(currentUserProvider);
    final actionState = ref.watch(profileActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(profileActionProvider, (prev, next) {
      if (next is AsyncData && prev is AsyncLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() {
          _editingPass = false;
          _currentPass.clear();
          _newPass.clear();
        });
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

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('My Profile'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _openEditor(user),
            icon: const Icon(Icons.edit_rounded, color: AppColors.secondary),
          ),
        ],
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            _ProfileCover(user: user, onEditPhoto: () => _changePhoto(user)),
            const SizedBox(height: 16),
            _StatsRow(user: user),
            const SizedBox(height: 26),
            SectionHeader(
              title: 'Personal information',
              trailing: TextButton.icon(
                onPressed: () => _openEditor(user),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.badge_outlined,
                    label: 'Full name',
                    value: user.displayName,
                  ),
                  _divider(),
                  _InfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email,
                  ),
                  _divider(),
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value:
                        (user.phoneNumber == null || user.phoneNumber!.isEmpty)
                        ? 'Not set'
                        : user.phoneNumber!,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionHeader(title: 'Employment'),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.work_outline_rounded,
                    label: 'Designation',
                    value:
                        (user.designation == null || user.designation!.isEmpty)
                        ? user.appRole.defaultDesignation
                        : user.designation!,
                  ),
                  _divider(),
                  _InfoRow(
                    icon: Icons.apartment_rounded,
                    label: 'Department',
                    value: (user.department == null || user.department!.isEmpty)
                        ? 'Unassigned'
                        : user.department!,
                  ),
                  _divider(),
                  _InfoRow(
                    icon: Icons.shield_outlined,
                    label: 'Access role',
                    value: user.appRole.portalLabel,
                  ),
                  _divider(),
                  _InfoRow(
                    icon: Icons.event_outlined,
                    label: 'Joined',
                    value: DateFormat('dd MMM yyyy').format(user.createdAt),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionHeader(title: 'Security'),
            const SizedBox(height: 12),
            GlassCard(
              child: Form(
                key: _passFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Password',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _editingPass = !_editingPass;
                            if (!_editingPass) {
                              _currentPass.clear();
                              _newPass.clear();
                            }
                          }),
                          icon: Icon(
                            _editingPass
                                ? Icons.close_rounded
                                : Icons.lock_reset_rounded,
                            color: _editingPass
                                ? AppColors.error
                                : AppColors.secondary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    if (_editingPass) ...[
                      const SizedBox(height: 4),
                      AppTextField(
                        controller: _currentPass,
                        hintText: 'Current password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: true,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _newPass,
                        hintText: 'New password',
                        prefixIcon: Icons.lock_rounded,
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (v.length < 6) return 'At least 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      GradientButton(
                        label: 'Update password',
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _savePassword,
                      ),
                    ] else
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Tap the lock icon to securely change your password.',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            OutlinedButton.icon(
              onPressed: _confirmSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Sign out',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(color: AppColors.border, height: 24);

  void _openEditor(UserEntity user) {
    final nameCtrl = TextEditingController(text: user.displayName);
    final phoneCtrl = TextEditingController(text: user.phoneNumber ?? '');
    final desigCtrl = TextEditingController(text: user.designation ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Edit profile',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    _changePhoto(user);
                  },
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AppAvatar(
                            photoUrl: user.photoUrl,
                            initials: user.initials,
                            size: 72,
                            borderRadius: 22,
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.card,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Change photo',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: nameCtrl,
                labelText: 'Full name',
                hintText: 'Your name',
                prefixIcon: Icons.person_outline_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: phoneCtrl,
                labelText: 'Phone',
                hintText: '+92 3XX XXXXXXX',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: desigCtrl,
                labelText: 'Designation',
                hintText: 'e.g. Software Engineer',
                prefixIcon: Icons.work_outline_rounded,
              ),
              const SizedBox(height: 22),
              GradientButton(
                label: 'Save changes',
                icon: Icons.save_rounded,
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  ref
                      .read(profileActionProvider.notifier)
                      .updateDetails(
                        displayName: nameCtrl.text,
                        phoneNumber: phoneCtrl.text,
                        designation: desigCtrl.text,
                      );
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCover extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onEditPhoto;
  const _ProfileCover({required this.user, required this.onEditPhoto});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: AppColors.primary.withValues(alpha: 0.3),
      child: Column(
        children: [
          Container(
            height: 84,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: BrandLogo(
                  height: BrandLogoSizing.compactLockup(context),
                  glow: false,
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -34),
            child: Column(
              children: [
                GestureDetector(
                  onTap: onEditPhoto,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AppAvatar(
                        photoUrl: user.photoUrl,
                        initials: user.initials,
                        size: 76,
                        borderRadius: 24,
                        borderWidth: 4,
                        borderColor: AppColors.card,
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.card,
                              width: 2.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.displayName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  (user.designation == null || user.designation!.isEmpty)
                      ? user.appRole.defaultDesignation
                      : user.designation!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 10),
                StatusBadge(
                  label: user.appRole.portalLabel,
                  type: _roleType(user.appRole),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  StatusType _roleType(AppRole role) {
    switch (role) {
      case AppRole.superAdmin:
      case AppRole.admin:
        return StatusType.success;
      case AppRole.manager:
        return StatusType.info;
      case AppRole.recruiter:
        return StatusType.warning;
      case AppRole.employee:
        return StatusType.neutral;
    }
  }
}

class _StatsRow extends StatelessWidget {
  final UserEntity user;
  const _StatsRow({required this.user});

  String get _tenure {
    final days = DateTime.now().difference(user.createdAt).inDays;
    if (days < 30) return '$days d';
    if (days < 365) return '${(days / 30).floor()} mo';
    final years = days / 365;
    return '${years.toStringAsFixed(1)} yr';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(
          icon: Icons.apartment_rounded,
          value: (user.department == null || user.department!.isEmpty)
              ? '—'
              : user.department!,
          label: 'Department',
        ),
        const SizedBox(width: 12),
        _StatTile(
          icon: Icons.schedule_rounded,
          value: _tenure,
          label: 'Tenure',
        ),
        const SizedBox(width: 12),
        _StatTile(
          icon: user.isActive ? Icons.verified_rounded : Icons.block_rounded,
          value: user.isActive ? 'Active' : 'Disabled',
          label: 'Status',
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.secondary, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.secondary, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
