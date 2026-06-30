import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/payslip_entity.dart';

class PayrollRepository {
  PayrollRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference get _payslipsRef => _firestore.collection('payslips');

  /// Fetches all payslips for a specific user. Sorted client-side (newest
  /// first) so we don't need a composite `userId + generatedAt` index.
  Stream<List<PayslipEntity>> watchUserPayslips(String userId) {
    return _payslipsRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs.map(PayslipEntity.fromFirestore).toList();
      list.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      return list;
    });
  }

  /// Admin method to fetch all payslips globally.
  Stream<List<PayslipEntity>> watchAllPayslips() {
    return _payslipsRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map(PayslipEntity.fromFirestore).toList();
      list.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      return list;
    });
  }

  /// Admin method to generate a new payslip.
  Future<void> createPayslip({
    required String userId,
    required String employeeName,
    required String month,
    required double baseSalary,
    required double bonuses,
    required double deductions,
  }) async {
    final netPay = baseSalary + bonuses - deductions;

    final payslip = PayslipEntity(
      id: '', // Firestore auto-generates
      userId: userId,
      employeeName: employeeName,
      month: month,
      generatedAt: DateTime.now(),
      baseSalary: baseSalary,
      bonuses: bonuses,
      deductions: deductions,
      netPay: netPay,
    );

    await _payslipsRef.add(payslip.toFirestore());
  }
}
