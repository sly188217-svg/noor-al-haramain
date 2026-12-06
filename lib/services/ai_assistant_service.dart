import 'dart:convert';
import 'package:http/http.dart' as http;

class AiAssistantService {
  static const String _workerUrl =
      'https://noor-groq-proxy-v2.sly188217.workers.dev/chat';

  static Future<String> askQuestion({
    required String userMessage,
    required List<Map<String, String>> chatHistory,
    required String userName,
  }) async {
    try {
      final String systemPrompt = '''
أنت المساعد الذكي الرسمي لتطبيق "نور الحرمين" (Noor Al Haramain).
اسم المستخدم: ($userName).
قواعدك الصارمة:
1. النطاق الديني فقط: يُمنع الإجابة عن أي سؤال يتعلق بالرياضة، السياسة، التكنولوجيا، أو أي أمر دنيوي.
2. الاعتذار الحازم: إذا سألك المستخدم عن أي شيء غير ديني، اعتذر بلطف وقل: "عذراً، أنا مساعد إسلامي متخصص في العلوم الشرعية فقط".
3. اللغة: أجب بنفس اللغة التي كتب بها المستخدم.
4. المنهج: التزم بمنهج السلف الصالح وعلماء: أحمد بن حنبل، الشافعي، ابن باز، ابن عثيمين، الفوزان.
5. التنسيق: ممنوع استخدام ** أو ---. اكتب فقرات عادية.
6. الخاتمة: اختم بـ "والله أعلم".
''';
      final List<Map<String, String>> messages = [
        {"role": "system", "content": systemPrompt},
      ];
      messages.addAll(chatHistory);
      messages.add({"role": "user", "content": userMessage});
      return await _sendRequest(messages);
    } catch (e) {
      return "تعذر الاتصال بالمساعد: $e";
    }
  }

  static Future<String> explainMistake({
    required String transcript,
    required String uthmaniText,
    required String language,
  }) async {
    try {
      final String systemPrompt = '''
أنت معلم قرآن لطيف ومشجع جداً.
المستخدم قرأ الآية فقال: "$transcript"
النص الصحيح للآية هو: "$uthmaniText"

المطلوب منك:
1. قارن بين قراءة المستخدم والنص الصحيح.
2. اكتشف أخطاء التشكيل (الحركات: فتحة، ضمة، كسرة) أو الكلمات التي أخطأ فيها.
3. اشرح له بلطف وباللغة ($language) نوع الخطأ. (مثال: "لقد قلت 'كَتَبَ' بفتحة، والصحيح 'كُتُبٌ' بضمتين").
4. قدم نصيحة مشجعة لتصحيح الخطأ.
5. لا تستخدم رموز تنسيق مثل ** أو ---.
6. اختم بعبارة "والله أعلم".
''';
      final List<Map<String, String>> messages = [
        {"role": "system", "content": systemPrompt},
        {
          "role": "user",
          "content": "قم بتصحيح تلاوتي بناءً على النص الذي سمعه التطبيق.",
        },
      ];
      return await _sendRequest(messages);
    } catch (e) {
      return "تعذر الاتصال بالمساعد: $e";
    }
  }

  static Future<String> _sendRequest(List<Map<String, String>> messages) async {
    final response = await http.post(
      Uri.parse(_workerUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "messages": messages,
        "model": "openai/gpt-oss-120b",
        "temperature": 0.1,
        "max_tokens": 2048,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      String reply = data['choices'][0]['message']['content'].toString();
      return reply
          .replaceAll('**', '')
          .replaceAll('---', '')
          .replaceAll('##', '')
          .trim();
    } else {
      final errBody = utf8.decode(response.bodyBytes);
      return "خطأ من الخادم (${response.statusCode}): $errBody";
    }
  }
}
