import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../core/payslip_pdf_generator.dart';
import '../providers/payroll_provider.dart';

class EmployeePayslipsPage extends ConsumerWidget {
  const EmployeePayslipsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payslipsAsync = ref.watch(userPayslipsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('My Payslips'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: payslipsAsync.when(
          data: (payslips) {
            if (payslips.isEmpty) {
              return const AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No Payslips Found',
                subtitle: 'You do not have any payslips available yet.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: payslips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ps = payslips[index];

                return InkWell(
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      // Generate PDF and preview/share
                      final pdfBytes = await PayslipPdfGenerator.generate(ps);
                      await Printing.layoutPdf(
                        onLayout: (_) => pdfBytes,
                        name: 'Payslip_${ps.month}_${ps.employeeName}.pdf',
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Could not open payslip: $e')),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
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
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.accentPurple.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppColors.accentPurple,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ps.month,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Generated on ${_formatDate(ps.generatedAt)}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(ps.netPay),
                              style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(
                              label: ps.status.toUpperCase(),
                              type: StatusType.success,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: AppShimmerList(itemCount: 4, itemHeight: 140),
          ),
          error: (err, _) => Center(
            child: Text(
              'Error loading payslips: $err',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
