import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/payroll_repository.dart';
import '../../domain/entities/payslip_entity.dart';

final payrollRepositoryProvider = Provider<PayrollRepository>((ref) {
  return PayrollRepository(firestore: ref.watch(firestoreProvider));
});

// Stream of payslips for the currently logged-in user
final userPayslipsProvider = StreamProvider<List<PayslipEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  return ref.watch(payrollRepositoryProvider).watchUserPayslips(user.uid);
});

// Stream of all payslips (for Admin)
final allPayslipsProvider = StreamProvider<List<PayslipEntity>>((ref) {
  return ref.watch(payrollRepositoryProvider).watchAllPayslips();
});

// Action provider for generating payslips
final payrollActionProvider =
    NotifierProvider<PayrollActionNotifier, AsyncValue<void>>(
      PayrollActionNotifier.new,
    );

class PayrollActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> generatePayslip({
    required String userId,
    required String employeeName,
    required String month,
    required double baseSalary,
    required double bonuses,
    required double deductions,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(payrollRepositoryProvider)
          .createPayslip(
            userId: userId,
            employeeName: employeeName,
            month: month,
            baseSalary: baseSalary,
            bonuses: bonuses,
            deductions: deductions,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
