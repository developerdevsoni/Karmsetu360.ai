import 'dart:html' as html;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/utils/mock_data.dart';

Future<void> savePayslipPdf(Employee emp, Map<String, double> calc) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Padding(
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'EDUSTAFF ADMIN PORTAL',
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
                  ),
                  pw.Text(
                    'MONTHLY PAYSLIP',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700),
                  ),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 16),

              // Employee Info
              pw.Text('Employee Details:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Name: ${emp.name}'),
                      pw.Text('Email: ${emp.email}'),
                      pw.Text('Department: ${emp.department}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Designation: ${emp.designation}'),
                      pw.Text('Branch ID: ${emp.branchId}'),
                      pw.Text('Pay Period: Oct 2026'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),

              // Salary Breakdown table
              pw.Text('Salary Breakdown:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Item Description', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Base Salary')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('\$${calc['base']!.toStringAsFixed(2)}')),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Performance Bonus')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('+\$${calc['bonus']!.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.green))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('General Incentives')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('+\$${calc['incentives']!.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.green))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Overtime Pay')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('+\$${calc['overtime']!.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.green))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Late Penalties')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('-\$${calc['latePenalties']!.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.red))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Unpaid Leaves Deductions')),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('-\$${calc['unpaidLeaves']!.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.red))),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),

              // Net Salary
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('NET DISBURSED SALARY:', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text('\$${calc['net']!.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800)),
                ],
              ),
              pw.SizedBox(height: 48),

              // Signatures
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(width: 120, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Authorized Signature', style: pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 120, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Employee Signature', style: pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );

  final bytes = await pdf.save();
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.document.createElement('a') as html.AnchorElement
    ..href = url
    ..style.display = 'none'
    ..download = 'payslip_${emp.id}.pdf';
  html.document.body?.children.add(anchor);
  anchor.click();
  html.document.body?.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
}
