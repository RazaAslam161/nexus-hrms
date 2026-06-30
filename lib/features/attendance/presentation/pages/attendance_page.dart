import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/attendance_provider.dart';
import 'admin_attendance_page.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final todayRecordAsync = ref.watch(todayAttendanceProvider);
    final actionState = ref.watch(attendanceActionProvider);
    final isActioning = actionState is AsyncLoading;

    // Admins / super admins don't mark their own attendance — they monitor the
    // whole company in real time instead.
    if (user != null && user.isPrivileged) {
      return const _AdminMonitorScaffold();
    }

    // Listen for clock-in errors
    ref.listen<AsyncValue<void>>(attendanceActionProvider, (prev, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to mark attendance: ${next.error}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Attendance'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: user == null
            ? const SizedBox()
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ── Mark Attendance Section ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.access_time_filled_rounded,
                              color: AppColors.accentBlue,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Daily Attendance',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatFullDate(DateTime.now()),
                              style: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Status and Button
                            todayRecordAsync.when(
                              data: (record) {
                                final isMarked = record != null;

                                if (isMarked) {
                                  final signedOut = record.checkOutTime != null;
                                  return Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.successBg,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: AppColors.success.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.check_circle_rounded,
                                                  color: AppColors.success,
                                                  size: 22,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Checked In',
                                                  style: TextStyle(
                                                    color: AppColors.success,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              signedOut
                                                  ? 'In ${_formatTime(record.checkInTime)}  ·  Out ${_formatTime(record.checkOutTime!)}'
                                                  : 'Checked in at ${_formatTime(record.checkInTime)}',
                                              style: TextStyle(
                                                color: AppColors.success
                                                    .withValues(alpha: 0.85),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      if (signedOut)
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'You have signed out for today',
                                              style: TextStyle(
                                                color: AppColors.textTertiary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        )
                                      else
                                        GradientButton(
                                          label: 'Sign Out',
                                          icon: Icons.logout_rounded,
                                          isLoading: isActioning,
                                          gradientColors: const [
                                            AppColors.warning,
                                            AppColors.accentAmber,
                                          ],
                                          onPressed: isActioning
                                              ? null
                                              : () => ref
                                                    .read(
                                                      attendanceActionProvider
                                                          .notifier,
                                                    )
                                                    .clockOut(user.uid),
                                        ),
                                    ],
                                  );
                                }

                                return GradientButton(
                                  label: 'Mark Attendance',
                                  isLoading: isActioning,
                                  icon: Icons.fingerprint_rounded,
                                  onPressed: isActioning
                                      ? null
                                      : () {
                                          ref
                                              .read(
                                                attendanceActionProvider
                                                    .notifier,
                                              )
                                              .clockIn(user.uid);
                                        },
                                );
                              },
                              loading: () => const Padding(
                                padding: EdgeInsets.all(20),
                                child: AppShimmer(
                                  width: double.infinity,
                                  height: 160,
                                ),
                              ),
                              error: (err, _) => Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.errorBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Error checking status: $err',
                                  style: const TextStyle(
                                    color: AppColors.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── History Header ──
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Text(
                        'Attendance History',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),

                  // ── History List ──
                  _HistoryList(userId: user.uid),
                ],
              ),
      ),
    );
  }

  String _formatFullDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

/// AppBar + background wrapper around the real-time admin monitor.
class _AdminMonitorScaffold extends StatelessWidget {
  const _AdminMonitorScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Attendance Monitor'),
        centerTitle: false,
      ),
      body: const AppBackground(child: AdminAttendanceMonitor()),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  final String userId;

  const _HistoryList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    // Fetch last 30 days history
    final historyAsync = ref.watch(
      attendanceHistoryProvider((
        userId: userId,
        start: now.subtract(const Duration(days: 30)),
        end: now,
      )),
    );

    return historyAsync.when(
      data: (records) {
        if (records.isEmpty) {
          return const SliverToBoxAdapter(
            child: AppEmptyState(
              icon: Icons.history_rounded,
              title: 'No Attendance Records',
              subtitle: 'No check-ins found for this period.',
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final record = records[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.success,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDate(record.date),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.login_rounded,
                                  color: AppColors.textTertiary,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Marked at ${_formatTime(record.checkInTime)}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'PRESENT',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: records.length),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: AppShimmerList(itemCount: 4, itemHeight: 70),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Error loading history: $e',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}
