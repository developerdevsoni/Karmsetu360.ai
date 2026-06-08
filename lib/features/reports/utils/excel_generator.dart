import 'excel_generator_stub.dart'
    if (dart.library.html) 'excel_generator_web.dart'
    if (dart.library.io) 'excel_generator_mobile.dart';

class ExcelGenerator {
  ExcelGenerator._();

  static Future<void> generateAndSaveReport(String reportType, List<Map<String, dynamic>> data) async {
    await saveExcelReport(reportType, data);
  }
}
