import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class QuranCorrectionService {
  // ⚠️ ضع عنوان IP الخاص بالخادم الذي شغلت عليه server.py
  // مثال: 'http://192.168.1.100:8080'
  static const String _baseUrl = 'http://YOUR_SERVER_IP:8080';

  static Future<Map<String, dynamic>?> analyzeRecitation(File audioFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/correct'),
      );
      
      request.files.add(await http.MultipartFile.fromPath('file', audioFile.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // النتيجة ستكون بتنسيق JSON يحتوي على قائمة بالأخطاء
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        print("خطأ من الخادم: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("فشل الاتصال بالخادم: $e");
      return null;
    }
  }
}
