import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

Future<void> saveExcelReport(String reportType, List<Map<String, dynamic>> data) async {
  final excel = Excel.createExcel();
  
  // Excel always creates a Sheet1 by default, let's rename it
  final sheetName = reportType.replaceAll(' ', '_');
  final Sheet sheet = excel[sheetName];

  if (data.isNotEmpty) {
    // Write header row
    final headers = data.first.keys.map((k) => TextCellValue(k)).toList();
    sheet.appendRow(headers);

    // Write content rows
    for (final map in data) {
      final values = map.values.map((v) => TextCellValue(v.toString())).toList();
      sheet.appendRow(values);
    }
  }

  // Remove default sheet if we created a custom named one
  if (sheetName != 'Sheet1') {
    excel.delete('Sheet1');
  }

  final output = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
  final file = File("${output.path}/report_$sheetName.xlsx");
  final bytes = excel.encode();
  if (bytes != null) {
    await file.writeAsBytes(bytes);
  }
}
