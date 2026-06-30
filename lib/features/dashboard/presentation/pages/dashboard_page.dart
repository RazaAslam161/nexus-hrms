import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../leave/presentation/providers/leave_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;
    final greeting = _getGreeting();

    // Fetch real data
    final todayRecordAsync = ref.watch(todayAttendanceProvider);
    final userLeavesAsync = ref.watch(userLeavesProvider);
    final photoUrl =
        ref.watch(myProfileStreamProvider).asData?.value?.photoUrl ??
        user?.photoUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      // Avatar — opens the profile.
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: AppAvatar(
                          photoUrl: photoUrl,
                          initials: user?.initials ?? '?',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting 👋',
                              style: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.displayName ?? 'Employee',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      BrandLogo.mark(
                        height: BrandLogoSizing.headerMark(context),
                      ),
                      const SizedBox(width: 10),
                      // Logout
                      _buildIconButton(
                        icon: Icons.logout_rounded,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Role Badge ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.accentBlue.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          (user?.role ?? 'employee').toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Quick Stats ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Overview'),
                      const SizedBox(height: 16),
                      // Today's Status Card
                      todayRecordAsync.when(
                        data: (record) {
                          String statusLabel = 'Not Clocked In';
                          Color accentColor = AppColors.textTertiary;
                          IconData icon = Icons.timer_off_rounded;

                          if (record != null) {
                            if (record.isMarked) {
                              statusLabel = 'Present';
                              accentColor = AppColors.success;
                              icon = Icons.check_circle_rounded;
                            }
                          }

                          return StatCard(
                            icon: icon,
                            value: statusLabel,
                            label: 'Today\'s Status',
                            accentColor: accentColor,
                          );
                        },
                        loading: () => const _SkeletonCard(),
                        error: (e, _) => const StatCard(
                          icon: Icons.error_rounded,
                          value: 'Error',
                          label: 'Today\'s Status',
                          accentColor: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Leave Balance Card
                      userLeavesAsync.when(
                        data: (leaves) {
                          final approvedDays = leaves
                              .where((l) => l.status == 'approved')
                              .fold(0, (sum, l) => sum + l.totalDays);
                          const total = AppConstants.annualLeaveEntitlement;
                          final balance = (total - approvedDays).clamp(
                            0,
                            total,
                          );

                          return StatCard(
                            icon: Icons.beach_access_rounded,
                            value: '$balance Days',
                            label: 'Leave Balance (out of $total)',
                            accentColor: AppColors.accentPurple,
                          );
                        },
                        loading: () => const _SkeletonCard(),
                        error: (e, _) => const StatCard(
                          icon: Icons.error_rounded,
                          value: 'Error',
                          label: 'Leave Balance',
                          accentColor: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // ── Quick Actions ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Quick Actions'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildActionTile(
                            context,
                            icon: Icons.fingerprint_rounded,
                            label: 'Mark\nAttendance',
                            color: AppColors.success,
                            onTap: () => context.push('/attendance'),
                          ),
                          const SizedBox(width: 12),
                          _buildActionTile(
                            context,
                            icon: Icons.event_note_rounded,
                            label: 'Apply\nLeave',
                            color: AppColors.accentPurple,
                            onTap: () => context.push('/leave'),
                          ),
                          const SizedBox(width: 12),
                          _buildActionTile(
                            context,
                            icon: Icons.people_outline_rounded,
                            label: 'Employee\nDirectory',
                            color: AppColors.accentBlue,
                            onTap: () => context.push('/employee-list'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Icon(icon, color: AppColors.textSecondary, size: 22),
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Sign Out',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to sign out?',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        ref.read(authControllerProvider.notifier).signOut();
                      },
                      child: const Text('Sign Out'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 90,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 100, height: 20, color: AppColors.surface),
              const SizedBox(height: 8),
              Container(width: 60, height: 12, color: AppColors.surface),
            ],
          ),
        ],
      ),
    );
  }
}
