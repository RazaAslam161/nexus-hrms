import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/holiday_provider.dart';
import '../widgets/holiday_form_dialog.dart';

class HolidaysPage extends ConsumerWidget {
  const HolidaysPage({super.key});

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Holiday?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to remove "$name" from the holiday calendar?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorBg,
              foregroundColor: AppColors.error,
              elevation: 0,
            ),
            onPressed: () {
              ref.read(holidayActionProvider.notifier).deleteHoliday(id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isAdmin = user?.isAdmin ?? false;

    final holidaysAsync = ref.watch(upcomingHolidaysProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Upcoming Holidays'),
        centerTitle: false,
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const HolidayFormDialog(),
                );
              },
              backgroundColor: AppColors.accentBlue,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text(
                'Add Holiday',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      body: AppBackground(
        child: holidaysAsync.when(
          data: (holidays) {
            if (holidays.isEmpty) {
              return const AppEmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No Upcoming Holidays',
                subtitle: 'There are no holidays scheduled for the future.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: holidays.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final holiday = holidays[index];

                // Formatting the date
                final monthFormat = DateFormat(
                  'MMM',
                ).format(holiday.date).toUpperCase();
                final dayFormat = DateFormat('dd').format(holiday.date);
                final yearFormat = DateFormat('yyyy').format(holiday.date);

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      // Calendar Tear-off Icon
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.accentBlue.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              monthFormat,
                              style: const TextStyle(
                                color: AppColors.accentBlue,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dayFormat,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              holiday.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              yearFormat,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isAdmin)
                        IconButton(
                          onPressed: () => _confirmDelete(
                            context,
                            ref,
                            holiday.id,
                            holiday.name,
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                          tooltip: 'Delete',
                        ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: AppShimmerList(itemCount: 4),
          ),
          error: (err, _) => Center(
            child: Text(
              'Error loading holidays: $err',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ),
    );
  }
}
