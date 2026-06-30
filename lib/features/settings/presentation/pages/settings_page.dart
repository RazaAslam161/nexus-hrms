import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/rbac/rbac.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _nameFormKey = GlobalKey<FormState>();
  final _passFormKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _currentPass = TextEditingController();
  final _newPass = TextEditingController();

  bool _editingName = false;
  bool _editingPass = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(currentUserProvider)?.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentPass.dispose();
    _newPass.dispose();
    super.dispose();
  }

  void _saveName() {
    if (!_nameFormKey.currentState!.validate()) return;
    ref
        .read(profileActionProvider.notifier)
        .updateName(_nameController.text.trim());
  }

  void _savePassword() {
    if (!_passFormKey.currentState!.validate()) return;
    ref
        .read(profileActionProvider.notifier)
        .changePassword(_currentPass.text, _newPass.text);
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
    final user = ref.watch(currentUserProvider);
    final photoUrl =
        ref.watch(myProfileStreamProvider).asData?.value?.photoUrl ??
        user?.photoUrl;
    final actionState = ref.watch(profileActionProvider);
    final isLoading = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(profileActionProvider, (prev, next) {
      if (next is AsyncData && prev is AsyncLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved successfully'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() {
          _editingName = false;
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
        title: const Text('Settings'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            _ProfileHeader(
              name: user.displayName,
              email: user.email,
              initials: user.initials,
              photoUrl: photoUrl,
              role: user.appRole,
              onTap: () => context.push('/profile'),
            ),
            const SizedBox(height: 28),

            const SectionHeader(title: 'Personal information'),
            const SizedBox(height: 12),
            GlassCard(
              child: Form(
                key: _nameFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Display name',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _editingName = !_editingName;
                            if (!_editingName) {
                              _nameController.text = user.displayName;
                            }
                          }),
                          icon: Icon(
                            _editingName
                                ? Icons.close_rounded
                                : Icons.edit_rounded,
                            color: _editingName
                                ? AppColors.error
                                : AppColors.secondary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AppTextField(
                      controller: _nameController,
                      hintText: 'Display name',
                      prefixIcon: Icons.person_outline_rounded,
                      enabled: _editingName,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Name cannot be empty'
                          : null,
                    ),
                    if (_editingName) ...[
                      const SizedBox(height: 16),
                      GradientButton(
                        label: 'Save name',
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _saveName,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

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
            const SizedBox(height: 28),

            const SectionHeader(
              title: 'Notifications',
              subtitle: 'Choose how each category reaches you',
            ),
            const SizedBox(height: 12),
            const _NotificationPrefsCard(),
            const SizedBox(height: 28),

            const SectionHeader(title: 'Support'),
            const SizedBox(height: 12),
            const _SupportCard(),
            const SizedBox(height: 28),

            const SectionHeader(title: 'About'),
            const SizedBox(height: 12),
            const _AboutCard(),
            const SizedBox(height: 28),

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
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String initials;
  final String? photoUrl;
  final AppRole role;
  final VoidCallback? onTap;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.initials,
    required this.photoUrl,
    required this.role,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary.withValues(alpha: 0.22),
          AppColors.secondary.withValues(alpha: 0.08),
        ],
      ),
      borderColor: AppColors.primary.withValues(alpha: 0.3),
      child: Row(
        children: [
          AppAvatar(
            photoUrl: photoUrl,
            initials: initials,
            size: 64,
            borderRadius: 20,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.statValue.copyWith(fontSize: 20),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                StatusBadge(label: role.portalLabel, type: _roleType(role)),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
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

class _NotificationPrefsCard extends ConsumerWidget {
  const _NotificationPrefsCard();

  static const Map<String, String> _labels = {
    'leave': 'Leave updates',
    'payroll': 'Payroll & payslips',
    'review': 'Performance reviews',
    'announcement': 'Announcements',
    'system': 'System alerts',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPrefsProvider);

    return GlassCard(
      child: prefsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(8),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text(
          'Could not load preferences: $e',
          style: const TextStyle(color: AppColors.error),
        ),
        data: (prefs) => Column(
          children: [
            for (final key in NotificationPrefs.categoryKeys) ...[
              _PrefRow(
                label: _labels[key] ?? key,
                email: prefs.categories[key]?.email ?? true,
                inApp: prefs.categories[key]?.inApp ?? true,
                onEmail: (v) => ref
                    .read(settingsControllerProvider)
                    .savePrefs(prefs.copyWith(key, email: v)),
                onInApp: (v) => ref
                    .read(settingsControllerProvider)
                    .savePrefs(prefs.copyWith(key, inApp: v)),
              ),
              if (key != NotificationPrefs.categoryKeys.last)
                const Divider(color: AppColors.border, height: 22),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrefRow extends StatelessWidget {
  final String label;
  final bool email;
  final bool inApp;
  final ValueChanged<bool> onEmail;
  final ValueChanged<bool> onInApp;

  const _PrefRow({
    required this.label,
    required this.email,
    required this.inApp,
    required this.onEmail,
    required this.onInApp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _ChannelToggle(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: email,
              onChanged: onEmail,
            ),
            const SizedBox(width: 10),
            _ChannelToggle(
              icon: Icons.notifications_active_outlined,
              label: 'In-app',
              value: inApp,
              onChanged: onInApp,
            ),
          ],
        ),
      ],
    );
  }
}

class _ChannelToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ChannelToggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: value
                ? AppColors.primary.withValues(alpha: 0.14)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: value ? AppColors.secondary : AppColors.textTertiary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: value ? AppColors.textPrimary : AppColors.textTertiary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(
                value ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 16,
                color: value ? AppColors.secondary : AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          _ContactRow(
            icon: Icons.mail_outline_rounded,
            label: AppConstants.companyEmail,
            onTap: () => _copy(context, AppConstants.companyEmail),
          ),
          const Divider(color: AppColors.border, height: 22),
          _ContactRow(
            icon: Icons.language_rounded,
            label: AppConstants.companyWebsite,
            onTap: () => _copy(context, AppConstants.companyWebsite),
          ),
          const Divider(color: AppColors.border, height: 22),
          _ContactRow(
            icon: Icons.phone_outlined,
            label: AppConstants.companyPhone,
            onTap: () => _copy(context, AppConstants.companyPhone),
          ),
        ],
      ),
    );
  }

  void _copy(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: $value'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
          const Icon(
            Icons.copy_rounded,
            color: AppColors.textTertiary,
            size: 16,
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppConstants.appName} · ${AppConstants.companyName}',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            AppConstants.companyTagline,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          SizedBox(height: 10),
          Text(
            'Version ${AppConstants.appVersion} (${AppConstants.appBuildNumber})',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
