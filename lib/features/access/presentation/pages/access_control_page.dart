import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/rbac/rbac.dart';
import '../../../../core/services/seed_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/access_provider.dart';

class AccessControlPage extends ConsumerWidget {
  const AccessControlPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final async = ref.watch(managedUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Access Control'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load users',
            subtitle: '$e',
          ),
          data: (users) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              GlassCard(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                borderColor: AppColors.primary.withValues(alpha: 0.3),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.secondary,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'New logins are created via sign-up or the Firebase console. Manage each account\'s role, status and permissions here.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (me?.isSuperAdmin ?? false) ...[
                const SizedBox(height: 16),
                const _SeedDataCard(),
              ],
              const SizedBox(height: 20),
              Text(
                'Company access registry (${users.length})',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final u in users) ...[
                _UserCard(
                  user: u,
                  isSelf: u.uid == me?.uid,
                  onManage: () => _openEditor(context, ref, u, me),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openEditor(
    BuildContext context,
    WidgetRef ref,
    UserEntity user,
    UserEntity? me,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AccessEditor(user: user, me: me),
    );
  }
}

class _SeedDataCard extends ConsumerWidget {
  const _SeedDataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(seedActionProvider);
    final isLoading = state is AsyncLoading;

    ref.listen<AsyncValue<String?>>(seedActionProvider, (prev, next) {
      if (next is AsyncData && next.value != null) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.card,
            title: const Text('Sample data loaded'),
            content: SingleChildScrollView(
              child: Text(
                next.value!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ],
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Seeding failed: ${next.error}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return GlassCard(
      gradient: LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.16),
          AppColors.secondary.withValues(alpha: 0.06),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_fix_high_rounded, color: AppColors.secondary),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Load sample data',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Populate every module with a realistic MetaLabs demo dataset — team, departments, payroll, projects, recognition, reviews, recruitment, gigs, announcements and more. Safe to run once; existing data is left untouched.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          GradientButton(
            label: isLoading ? 'Loading…' : 'Populate modules',
            icon: Icons.cloud_upload_rounded,
            isLoading: isLoading,
            onPressed: isLoading
                ? null
                : () => ref.read(seedActionProvider.notifier).run(),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserEntity user;
  final bool isSelf;
  final VoidCallback onManage;

  const _UserCard({
    required this.user,
    required this.isSelf,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onManage,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isSelf) ...[
                      const SizedBox(width: 6),
                      const Text(
                        '(you)',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatusBadge(
                      label: user.appRole.shortLabel,
                      type: StatusType.info,
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: user.isActive ? 'ACTIVE' : 'DISABLED',
                      type: user.isActive
                          ? StatusType.success
                          : StatusType.neutral,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class _AccessEditor extends ConsumerStatefulWidget {
  final UserEntity user;
  final UserEntity? me;
  const _AccessEditor({required this.user, required this.me});

  @override
  ConsumerState<_AccessEditor> createState() => _AccessEditorState();
}

class _AccessEditorState extends ConsumerState<_AccessEditor> {
  late AppRole _role;
  late bool _active;
  late Set<String> _perms;

  @override
  void initState() {
    super.initState();
    _role = widget.user.appRole;
    _active = widget.user.isActive;
    _perms = widget.user.permissions.isNotEmpty
        ? widget.user.permissions.toSet()
        : {...(roleDefaults[_role] ?? const [])};
  }

  bool get _isSelf => widget.user.uid == widget.me?.uid;

  void _onRoleChanged(AppRole? role) {
    if (role == null) return;
    setState(() {
      _role = role;
      // Re-seed permissions from the new role's defaults for a coherent baseline.
      _perms = {...(roleDefaults[role] ?? const [])};
    });
  }

  void _save() {
    ref
        .read(accessActionProvider.notifier)
        .updateAccess(
          uid: widget.user.uid,
          role: _role.key,
          isActive: _active,
          permissions: _perms.toList()..sort(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(accessActionProvider) is AsyncLoading;

    ref.listen<AsyncValue<void>>(accessActionProvider, (prev, next) {
      if (next is AsyncData && prev is AsyncLoading) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Access updated'),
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

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, controller) => Column(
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.displayName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.user.email,
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                const Text(
                  'Role',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<AppRole>(
                      value: _role,
                      isExpanded: true,
                      dropdownColor: AppColors.card,
                      items: [
                        for (final r in AppRole.values)
                          DropdownMenuItem(value: r, child: Text(r.shortLabel)),
                      ],
                      onChanged: _onRoleChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Account active',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    _isSelf
                        ? 'You cannot disable your own account'
                        : 'Disabled accounts cannot sign in',
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                  onChanged: _isSelf
                      ? null
                      : (v) => setState(() => _active = v),
                ),
                const Divider(color: AppColors.border, height: 28),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Permissions',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${_perms.length} selected',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final entry in modulePermissions.entries)
                  _PermissionGroup(
                    module: entry.key,
                    actions: entry.value,
                    selected: _perms,
                    onToggle: (perm, val) => setState(() {
                      if (val) {
                        _perms.add(perm);
                      } else {
                        _perms.remove(perm);
                      }
                    }),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: GradientButton(
                label: 'Save access changes',
                icon: Icons.save_rounded,
                isLoading: isLoading,
                onPressed: isLoading ? null : _save,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionGroup extends StatelessWidget {
  final String module;
  final List<String> actions;
  final Set<String> selected;
  final void Function(String perm, bool value) onToggle;

  const _PermissionGroup({
    required this.module,
    required this.actions,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          title: Text(
            module[0].toUpperCase() + module.substring(1),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '${actions.where((a) => selected.contains('$module.$a')).length}/${actions.length} enabled',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
          children: [
            for (final a in actions)
              CheckboxListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                value: selected.contains('$module.$a'),
                onChanged: (v) => onToggle('$module.$a', v ?? false),
                title: Text(
                  '$module.$a',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
