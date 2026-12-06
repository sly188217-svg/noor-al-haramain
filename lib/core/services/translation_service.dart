import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TranslationService {
  static const List<Map<String, String>> languages = [
    {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
    {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
    {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
    {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
    {'code': 'tr', 'name': 'Türkçe', 'flag': '🇹🇷'},
    {'code': 'ur', 'name': 'اردو', 'flag': '🇵🇰'},
    {'code': 'id', 'name': 'Bahasa Indonesia', 'flag': '🇮🇩'},
    {'code': 'bn', 'name': 'বাংলা', 'flag': '🇧🇩'},
    {'code': 'fa', 'name': 'فارسی', 'flag': '🇮🇷'},
    {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'ru', 'name': 'Русский', 'flag': '🇷🇺'},
    {'code': 'zh', 'name': '中文', 'flag': '🇨🇳'},
    {'code': 'hi', 'name': 'हिन्दी', 'flag': '🇮🇳'},
    {'code': 'sw', 'name': 'Kiswahili', 'flag': '🇰🇪'},
    {'code': 'ml', 'name': 'മലയാളം', 'flag': '🇮🇳'},
    {'code': 'ta', 'name': 'தமிழ்', 'flag': '🇮🇳'},
    {'code': 'te', 'name': 'తెలుగు', 'flag': '🇮🇳'},
    {'code': 'so', 'name': 'Soomaali', 'flag': '🇸🇴'},
    {'code': 'ha', 'name': 'Hausa', 'flag': '🇳🇬'},
    {'code': 'yo', 'name': 'Yorùbá', 'flag': '🇳🇬'},
    {'code': 'ig', 'name': 'Igbo', 'flag': '🇳🇬'},
    {'code': 'am', 'name': 'አማርኛ', 'flag': '🇪🇹'},
    {'code': 'ps', 'name': 'پښتو', 'flag': '🇦🇫'},
    {'code': 'ku', 'name': 'Kurdî', 'flag': '🇮🇶'},
    {'code': 'az', 'name': 'Azərbaycan', 'flag': '🇦🇿'},
    {'code': 'uz', 'name': 'Oʻzbek', 'flag': '🇺🇿'},
    {'code': 'kk', 'name': 'Қазақ', 'flag': '🇰🇿'},
    {'code': 'ms', 'name': 'Bahasa Melayu', 'flag': '🇲🇾'},
    {'code': 'th', 'name': 'ไทย', 'flag': '🇹🇭'},
    {'code': 'vi', 'name': 'Tiếng Việt', 'flag': '🇻🇳'},
    {'code': 'ja', 'name': '日本語', 'flag': '🇯🇵'},
    {'code': 'ko', 'name': '한국어', 'flag': '🇰🇷'},
    {'code': 'it', 'name': 'Italiano', 'flag': '🇮🇹'},
    {'code': 'pt', 'name': 'Português', 'flag': '🇵🇹'},
    {'code': 'nl', 'name': 'Nederlands', 'flag': '🇳🇱'},
    {'code': 'pl', 'name': 'Polski', 'flag': '🇵🇱'},
    {'code': 'uk', 'name': 'Українська', 'flag': '🇺🇦'},
    {'code': 'ro', 'name': 'Română', 'flag': '🇷🇴'},
    {'code': 'el', 'name': 'Ελληνικά', 'flag': '🇬🇷'},
    {'code': 'sv', 'name': 'Svenska', 'flag': '🇸🇪'},
  ];

  static String _cachedLang = 'ar';
  static String get cachedLang => _cachedLang;

  // ✅ قاموس النصوص للواجهة (الذي كان مفقوداً)
  static const Map<String, Map<String, String>> _uiTexts = {
    'ar': {
      'app_name': 'نور الحرمين',
      'app_name_full': 'نور الحرمين العالمي',
      'welcome': 'مرحباً بك',
      'loading': 'جاري التحميل...',
      'error': 'حدث خطأ',
      'retry': 'إعادة المحاولة',
      'preparing': 'جاري التحضير...',
      'for_muslims': 'للمسلمين حول العالم',
      'prayer_times': 'أوقات الصلاة',
      'quran': 'القرآن الكريم',
      'adhan': 'الأذان',
      'settings': 'الإعدادات',
      'fajr': 'الفجر',
      'dhuhr': 'الظهر',
      'asr': 'العصر',
      'maghrib': 'المغرب',
      'isha': 'العشاء',
      'next_prayer': 'الصلاة القادمة',
      'remaining': 'المتبقي',
      'home': 'الرئيسية',
      'kids': 'الأطفال',
      'recitation': 'التلاوة',
      'read_with_me': 'اقرأ معي',
      'nav_prayer': 'الصلاة',
      'nav_quran': 'القرآن',
      'nav_library': 'المكتبة',
      'nav_azkar': 'الأذكار',
      'nav_ai': 'المساعد',
      'nav_settings': 'الإعدادات',
    },
    'en': {
      'app_name': 'Noor Al Haramain',
      'app_name_full': 'Noor Al Haramain Global',
      'welcome': 'Welcome',
      'loading': 'Loading...',
      'error': 'An error occurred',
      'retry': 'Retry',
      'preparing': 'Preparing...',
      'for_muslims': 'For Muslims Worldwide',
      'prayer_times': 'Prayer Times',
      'quran': 'The Holy Quran',
      'adhan': 'Adhan',
      'settings': 'Settings',
      'fajr': 'Fajr',
      'dhuhr': 'Dhuhr',
      'asr': 'Asr',
      'maghrib': 'Maghrib',
      'isha': 'Isha',
      'next_prayer': 'Next Prayer',
      'remaining': 'Remaining',
      'home': 'Home',
      'kids': 'Kids',
      'recitation': 'Recitation',
      'read_with_me': 'Read With Me',
      'nav_prayer': 'Prayer',
      'nav_quran': 'Quran',
      'nav_library': 'Library',
      'nav_azkar': 'Azkar',
      'nav_ai': 'Assistant',
      'nav_settings': 'Settings',
    },
  };

  static Future<String> getCurrentLang() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('translation_lang') ?? 'ar';
    _cachedLang = lang;
    return lang;
  }

  static Future<void> setLang(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('translation_lang', code);
    _cachedLang = code;
  }

  // ✅ دالة getText التي تسبب الخطأ
  static String getText(String lang, String key) {
    return _uiTexts[lang]?[key]
        ?? _uiTexts['en']?[key]
        ?? _uiTexts['ar']?[key]
        ?? key;
  }

  static String _getEditionCode(String lang) {
    const map = {
      'en': 'en.sahih', 'fr': 'fr.hamidullah', 'es': 'es.cortes',
      'tr': 'tr.diyanet', 'ur': 'ur.jalandhry', 'id': 'id.indonesian',
      'bn': 'bn.bengali', 'fa': 'fa.ansarian', 'de': 'de.aburida',
      'ru': 'ru.kuliev', 'zh': 'zh.jian', 'hi': 'hi.hindi',
      'sw': 'sw.barwani', 'ml': 'ml.abdulhameed', 'ta': 'ta.tamil',
      'te': 'te.maulana', 'so': 'so.abduh', 'ha': 'ha.gumi',
      'yo': 'yo.shaykh', 'ig': 'ig.rwwad', 'am': 'am.sadiq',
      'ps': 'ps.abdulwali', 'ku': 'ku.asan', 'az': 'az.mammadaliyev',
      'uz': 'uz.sodik', 'kk': 'kk.altay', 'ms': 'ms.basmeih',
      'th': 'th.thai', 'vi': 'vi.hassan', 'ja': 'ja.japanese',
      'ko': 'ko.korean', 'it': 'it.piccardo', 'pt': 'pt.elhayek',
      'nl': 'nl.keyzer', 'pl': 'pl.bielawskiego', 'uk': 'uk.drozboka',
      'ro': 'ro.grigore', 'el': 'el.greek', 'sv': 'sv.bernstrom',
    };
    return map[lang] ?? 'en.sahih';
  }

  static Future<String?> getAyahTranslation({
    required int surahNumber,
    required int ayahNumber,
    required String langCode,
  }) async {
    if (langCode == 'ar') return null;
    try {
      final edition = _getEditionCode(langCode);
      final url = 'https://api.alquran.cloud/v1/ayah/$surahNumber:$ayahNumber/$edition';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['data']['text'] as String?;
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('getAyahTranslation error: $e');
      return null;
    }
  }
}
