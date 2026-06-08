import 'dart:html' as html;
import 'package:excel/excel.dart';

Future<void> saveExcelReport(String reportType, List<Map<String, dynamic>> data) async {
  final excel = Excel.createExcel();
  final sheetName = reportType.replaceAll(' ', '_');
  final Sheet sheet = excel[sheetName];

  if (data.isNotEmpty) {
    // Write headers
    final headers = data.first.keys.map((k) => TextCellValue(k)).toList();
    sheet.appendRow(headers);

    // Write rows
    for (final map in data) {
      final values = map.values.map((v) => TextCellValue(v.toString())).toList();
      sheet.appendRow(values);
    }
  }

  if (sheetName != 'Sheet1') {
    excel.delete('Sheet1');
  }

  final bytes = excel.encode();
  if (bytes != null) {
    final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = 'report_$sheetName.xlsx';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }
}
