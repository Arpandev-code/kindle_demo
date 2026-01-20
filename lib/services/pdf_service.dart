import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class PdfService {
  static Future<File> downloadPdf(String url) async {
    final response = await http.get(Uri.parse(url));

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/document.pdf');

    await file.writeAsBytes(response.bodyBytes);
    return file;
  }
}
