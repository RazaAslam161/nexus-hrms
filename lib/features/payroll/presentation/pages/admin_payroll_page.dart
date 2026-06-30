import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../employee/presentation/providers/admin_employee_provider.dart';
import '../providers/payroll_provider.dart';

class AdminPayrollPage extends ConsumerStatefulWidget {
  const AdminPayrollPage({super.key});

  @override
  ConsumerState<AdminPayrollPage> createState() => _AdminPayrollPageState();
}

class _AdminPayrollPageState extends ConsumerState<AdminPayrollPage> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedUserId;
  String? _selectedUserName;

  final _monthController = TextEditingController();
  final _baseSalaryController = TextEditingController();
  final _bonusesController = TextEditingController();
  final _deductionsController = TextEditingController();

  @override
  void dispose() {
    _monthController.dispose();
    _baseSalaryController.dispose();
    _bonusesController.dispose();
    _deductionsController.dispose();
    super.dispose();
  }

  Future<void> _generatePayslip() async {
    if (!_formKey.currentState!.validate() || _selectedUserId == null) {
      if (_selectedUserId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an employee first'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    final base = double.tryParse(_baseSalaryController.text.trim()) ?? 0.0;
    final bonus = double.tryParse(_bonusesController.text.trim()) ?? 0.0;
    final deduct = double.tryParse(_deductionsController.text.trim()) ?? 0.0;
    final netPay = base + bonus - deduct;

    if (netPay < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Deductions exceed base salary + bonuses — net pay would be negative.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Confirm the computed figures before persisting a financial record.
    final confirmed = await _confirmPayslip(base, bonus, deduct, netPay);
    if (!confirmed || !mounted) return;

    await ref
        .read(payrollActionProvider.notifier)
        .generatePayslip(
          userId: _selectedUserId!,
          employeeName: _selectedUserName!,
          month: _monthController.text.trim(),
          baseSalary: base,
          bonuses: bonus,
          deductions: deduct,
        );
  }

  Future<bool> _confirmPayslip(
    double base,
    double bonus,
    double deduct,
    double net,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Confirm payslip'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Employee: ${_selectedUserName ?? '-'}'),
            Text('Month: ${_monthController.text.trim()}'),
            const Divider(),
            Text('Base salary: ${Formatters.currency(base)}'),
            Text('Bonuses: ${Formatters.currency(bonus)}'),
            Text('Deductions: -${Formatters.currency(deduct)}'),
            const SizedBox(height: 8),
            Text(
              'Net pay: ${Formatters.currency(net)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(allEmployeesProvider);
    final actionState = ref.watch(payrollActionProvider);
    final isGenerating = actionState is AsyncLoading;

    ref.listen<AsyncValue<void>>(payrollActionProvider, (prev, next) {
      if (next is AsyncData) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payslip generated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        _baseSalaryController.clear();
        _bonusesController.clear();
        _deductionsController.clear();
        setState(() {
          _selectedUserId = null;
          _selectedUserName = null;
        });
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${next.error}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Generate Payslip'),
        centerTitle: false,
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Select Employee',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // Employee Dropdown
                employeesAsync.when(
                  data: (employees) {
                    final activeEmps = employees
                        .where((e) => e.isActive)
                        .toList();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedUserId,
                          hint: const Text(
                            'Choose employee...',
                            style: TextStyle(color: AppColors.textTertiary),
                          ),
                          dropdownColor: AppColors.card,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textTertiary,
                          ),
                          items: activeEmps.map((emp) {
                            return DropdownMenuItem(
                              value: emp.uid,
                              child: Text(
                                emp.displayName,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedUserId = val;
                                _selectedUserName = activeEmps
                                    .firstWhere((e) => e.uid == val)
                                    .displayName;
                              });
                            }
                          },
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      const AppShimmer(width: double.infinity, height: 50),
                  error: (e, _) => Text('Error: $e'),
                ),

                const SizedBox(height: 24),
                const Text(
                  'Payslip Details',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _monthController,
                  hintText: 'Month (e.g. June 2026)',
                  prefixIcon: Icons.calendar_month_rounded,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _baseSalaryController,
                  hintText: 'Base Salary (Rs)',
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.requiredAmount,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _bonusesController,
                        hintText: 'Bonuses (Rs)',
                        prefixIcon: Icons.trending_up_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.optionalAmount,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTextField(
                        controller: _deductionsController,
                        hintText: 'Deductions (Rs)',
                        prefixIcon: Icons.trending_down_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.optionalAmount,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                GradientButton(
                  label: 'Generate & Save Payslip',
                  icon: Icons.receipt_long_rounded,
                  isLoading: isGenerating,
                  onPressed: isGenerating ? null : _generatePayslip,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
