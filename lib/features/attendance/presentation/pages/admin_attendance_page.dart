import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/rbac/rbac.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../employee/presentation/providers/admin_employee_provider.dart';
import '../../domain/entities/attendance_record.dart';
import '../providers/attendance_provider.dart';

/// Real-time, company-wide attendance monitor for super admins. Shows who is
/// present, who arrived late, who has signed out, and who is absent — all
/// synchronized live with Firestore against the company working hours.
class AdminAttendanceMonitor extends ConsumerStatefulWidget {
  const AdminAttendanceMonitor({super.key});

  @override
  ConsumerState<AdminAttendanceMonitor> createState() =>
      _AdminAttendanceMonitorState();
}

class _AdminAttendanceMonitorState
    extends ConsumerState<AdminAttendanceMonitor> {
  String _filter = 'all';
  late Timer _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Live clock so the header stays in sync with the company system.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(allEmployeesProvider);
    final attendanceAsync = ref.watch(todayAttendanceStreamProvider);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _liveHeader()),
        employeesAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: AppShimmerList(itemHeight: 72),
            ),
          ),
          error: (e, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Error loading team: $e',
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ),
          data: (employees) {
            final records = attendanceAsync.asData?.value ?? const [];
            final byUser = {for (final r in records) r.userId: r};

            final rows =
                employees
                    .where((e) => e.isActive)
                    .map((e) => _Row(e, byUser[e.uid]))
                    .toList()
                  ..sort(
                    (a, b) => a.employee.displayName.toLowerCase().compareTo(
                      b.employee.displayName.toLowerCase(),
                    ),
                  );

            final present = rows
                .where((r) => r.bucket == _Bucket.present)
                .length;
            final late = rows.where((r) => r.bucket == _Bucket.late).length;
            final out = rows.where((r) => r.bucket == _Bucket.out).length;
            final absent = rows.where((r) => r.bucket == _Bucket.absent).length;

            final filtered = rows.where((r) {
              switch (_filter) {
                case 'present':
                  return r.bucket == _Bucket.present;
                case 'late':
                  return r.bucket == _Bucket.late;
                case 'out':
                  return r.bucket == _Bucket.out;
                case 'absent':
                  return r.bucket == _Bucket.absent;
                default:
                  return true;
              }
            }).toList();

            return SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _summaryChip(
                        'all',
                        'All',
                        rows.length,
                        AppColors.textSecondary,
                      ),
                      _summaryChip(
                        'present',
                        'Present',
                        present,
                        AppColors.success,
                      ),
                      _summaryChip('late', 'Late', late, AppColors.warning),
                      _summaryChip(
                        'out',
                        'Signed out',
                        out,
                        AppColors.accentBlue,
                      ),
                      _summaryChip('absent', 'Absent', absent, AppColors.error),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: AppEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'Nobody here',
                      subtitle: 'No employees match this filter right now.',
                    ),
                  )
                else
                  ...filtered.map(
                    (r) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: _employeeTile(r),
                    ),
                  ),
                const SizedBox(height: 28),
              ]),
            );
          },
        ),
      ],
    );
  }

  Widget _liveHeader() {
    final isWorkingNow = _isWithinWorkingHours(_now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: GlassCard(
        borderColor: AppColors.primary.withValues(alpha: 0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.podcasts_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Live attendance',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Working hours · ${AppConstants.workingHoursLabel}',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (isWorkingNow ? AppColors.success : AppColors.warning)
                            .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isWorkingNow
                              ? AppColors.success
                              : AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isWorkingNow ? 'OPEN' : 'CLOSED',
                        style: TextStyle(
                          color: isWorkingNow
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('hh:mm:ss a').format(_now),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    DateFormat('EEE, dd MMM yyyy').format(_now),
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryChip(String id, String label, int count, Color color) {
    final selected = _filter == id;
    return GestureDetector(
      onTap: () => setState(() => _filter = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : AppColors.card,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _employeeTile(_Row row) {
    final e = row.employee;
    final r = row.record;
    final meta = row.statusMeta;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          AppAvatar(photoUrl: e.photoUrl, initials: e.initials, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if ((e.department ?? '').isNotEmpty) e.department,
                    e.appRole.portalLabel,
                  ].whereType<String>().join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _timePill(
                      Icons.login_rounded,
                      'In',
                      r == null ? '—' : _fmt(r.checkInTime),
                    ),
                    const SizedBox(width: 8),
                    _timePill(
                      Icons.logout_rounded,
                      'Out',
                      (r?.checkOutTime) == null ? '—' : _fmt(r!.checkOutTime!),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: meta.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              meta.label,
              style: TextStyle(
                color: meta.color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timePill(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textTertiary),
          const SizedBox(width: 4),
          Text(
            '$label $value',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) => DateFormat('hh:mm a').format(dt);

  bool _isWithinWorkingHours(DateTime t) {
    final start = DateTime(t.year, t.month, t.day, AppConstants.workStartHour);
    final end = DateTime(t.year, t.month, t.day, AppConstants.workEndHour);
    return !t.isBefore(start) && !t.isAfter(end);
  }
}

enum _Bucket { present, late, out, absent }

class _StatusMeta {
  final String label;
  final Color color;
  const _StatusMeta(this.label, this.color);
}

class _Row {
  final UserEntity employee;
  final AttendanceRecord? record;
  const _Row(this.employee, this.record);

  _Bucket get bucket {
    if (record == null) return _Bucket.absent;
    if (record!.isSignedOut) return _Bucket.out;
    if (record!.isLate) return _Bucket.late;
    return _Bucket.present;
  }

  _StatusMeta get statusMeta {
    switch (bucket) {
      case _Bucket.present:
        return const _StatusMeta('PRESENT', AppColors.success);
      case _Bucket.late:
        return const _StatusMeta('LATE', AppColors.warning);
      case _Bucket.out:
        return const _StatusMeta('SIGNED OUT', AppColors.accentBlue);
      case _Bucket.absent:
        return const _StatusMeta('ABSENT', AppColors.error);
    }
  }
}
