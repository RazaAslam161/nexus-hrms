import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/formatters.dart';
import '../domain/entities/payslip_entity.dart';

class PayslipPdfGenerator {
  /// Generates the PDF document for a given payslip
  static Future<Uint8List> generate(PayslipEntity payslip) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'NEXUS HRMS',
                        style: const pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromInt(0xFF7F63F4),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Meta Labs Tech · Official Salary Slip',
                        style: const pw.TextStyle(
                          fontSize: 14,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    payslip.month.toUpperCase(),
                    style: const pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 40),

              // Employee Info
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoColumn('Employee Name', payslip.employeeName),
                    _buildInfoColumn('Employee ID', _shortId(payslip.userId)),
                    _buildInfoColumn(
                      'Date Generated',
                      _formatDate(payslip.generatedAt),
                    ),
                    _buildInfoColumn('Status', payslip.status.toUpperCase()),
                  ],
                ),
              ),
              pw.SizedBox(height: 40),

              // Salary Breakdown
              pw.Text(
                'Salary Breakdown',
                style: const pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 10),

              _buildLineItem('Base Salary', payslip.baseSalary),
              _buildLineItem('Allowances & Bonuses', payslip.bonuses),
              _buildLineItem(
                'Deductions',
                payslip.deductions,
                isDeduction: true,
              ),

              pw.SizedBox(height: 10),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 10),

              // Net Pay
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Net Pay',
                    style: const pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    Formatters.currency(payslip.netPay),
                    style: const pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green700,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 60),

              // Footer
              pw.Center(
                child: pw.Text(
                  'This is a computer generated document. No signature is required.',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey500,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildInfoColumn(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: const pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Firestore uids are 28 chars; show a stable short prefix, but never crash
  /// on a short/empty id (fromFirestore defaults userId to '').
  static String _shortId(String userId) {
    final id = userId.length >= 8 ? userId.substring(0, 8) : userId;
    return id.toUpperCase();
  }

  static pw.Widget _buildLineItem(
    String label,
    double amount, {
    bool isDeduction = false,
  }) {
    final amountStr = Formatters.currency(amount);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 14)),
          pw.Text(
            isDeduction ? '-$amountStr' : amountStr,
            style: pw.TextStyle(
              fontSize: 14,
              color: isDeduction ? PdfColors.red700 : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
