import 'package:cloud_firestore/cloud_firestore.dart';

class PayslipEntity {
  final String id;
  final String userId;
  final String employeeName;
  final String month; // e.g. "June 2026"
  final DateTime generatedAt;
  final double baseSalary;
  final double bonuses;
  final double deductions;
  final double netPay;
  final String status; // 'paid', 'pending'

  const PayslipEntity({
    required this.id,
    required this.userId,
    required this.employeeName,
    required this.month,
    required this.generatedAt,
    required this.baseSalary,
    required this.bonuses,
    required this.deductions,
    required this.netPay,
    this.status = 'paid',
  });

  factory PayslipEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PayslipEntity(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      employeeName: data['employeeName'] as String? ?? 'Unknown',
      month: data['month'] as String? ?? '',
      generatedAt:
          (data['generatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      baseSalary: (data['baseSalary'] as num?)?.toDouble() ?? 0.0,
      bonuses: (data['bonuses'] as num?)?.toDouble() ?? 0.0,
      deductions: (data['deductions'] as num?)?.toDouble() ?? 0.0,
      netPay: (data['netPay'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? 'paid',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'employeeName': employeeName,
      'month': month,
      'generatedAt': Timestamp.fromDate(generatedAt),
      'baseSalary': baseSalary,
      'bonuses': bonuses,
      'deductions': deductions,
      'netPay': netPay,
      'status': status,
    };
  }
}
