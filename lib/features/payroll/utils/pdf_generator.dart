import '../../../../core/utils/mock_data.dart';
import 'pdf_generator_stub.dart'
    if (dart.library.html) 'pdf_generator_web.dart'
    if (dart.library.io) 'pdf_generator_mobile.dart';

class PdfGenerator {
  PdfGenerator._();

  static Future<void> generateAndSavePayslip(Employee emp, Map<String, double> calc) async {
    await savePayslipPdf(emp, calc);
  }
}
