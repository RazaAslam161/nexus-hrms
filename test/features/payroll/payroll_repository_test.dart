import 'package:advanced_hrms_mobile/features/payroll/data/repositories/payroll_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'createPayslip computes net pay = base + bonuses - deductions',
    () async {
      final fs = FakeFirebaseFirestore();
      final repo = PayrollRepository(firestore: fs);

      await repo.createPayslip(
        userId: 'u1',
        employeeName: 'U',
        month: 'June 2026',
        baseSalary: 50000,
        bonuses: 5000,
        deductions: 2000,
      );

      final list = await repo.watchUserPayslips('u1').first;
      expect(list, hasLength(1));
      expect(list.single.netPay, 53000);
      expect(list.single.status, 'paid');
    },
  );
}
