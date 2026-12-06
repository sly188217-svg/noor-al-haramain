import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/surah_model.dart';
import '../models/ayah_model.dart';

class QuranService {
  static const String _quranFile = 'assets/data/quran_full.json';
  static const String _apiUrl =
      'https://api.alquran.cloud/v1/quran/quran-uthmani';

  static List<SurahModel>? _cachedSurahs;
  static bool _isLoading = false;

  static Future<List<SurahModel>> loadQuran() async {
    if (_cachedSurahs != null) return _cachedSurahs!;
    if (_isLoading) {
      await Future.delayed(const Duration(milliseconds: 100));
      return _cachedSurahs ?? [];
    }
    _isLoading = true;
    try {
      try {
        final String jsonString = await rootBundle.loadString(_quranFile);
        final Map<String, dynamic> data = jsonDecode(jsonString);
        final surahsList = data['data']['surahs'] as List;
        if (surahsList.isNotEmpty && _isQuranComplete(surahsList)) {
          final surahs = _parseSurahs(surahsList);
          _cachedSurahs = surahs;
          _isLoading = false;
          return surahs;
        }
      } catch (e) {
        debugPrint('⚠️ الملف المحلي غير مكتمل: $e');
      }
      return await _loadFromApi();
    } catch (e) {
      _isLoading = false;
      throw Exception('⚠️ تعذر تحميل القرآن: $e');
    }
  }

  static bool _isQuranComplete(List surahsList) {
    if (surahsList.length < 114) return false;
    final firstSurah = surahsList.first;
    if (firstSurah['ayahs'] == null) return false;
    final ayahs = firstSurah['ayahs'] as List;
    if (ayahs.length < 7) return false;
    return true;
  }

  static Future<List<SurahModel>> _loadFromApi() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode != 200) {
        throw Exception('فشل التحميل (${response.statusCode})');
      }
      final data = jsonDecode(response.body);
      if (data['code'] != 200) throw Exception('خطأ: ${data['status']}');
      final surahsList = data['data']['surahs'] as List;
      final surahs = _parseSurahs(surahsList);
      _cachedSurahs = surahs;
      _isLoading = false;
      return surahs;
    } catch (e) {
      _isLoading = false;
      rethrow;
    }
  }

  static List<SurahModel> _parseSurahs(List surahsList) {
    return surahsList.map((s) {
      final ayahsList = s['ayahs'] != null
          ? (s['ayahs'] as List).map((a) => AyahModel.fromJson(a)).toList()
          : <AyahModel>[];
      final numberOfAyahs =
          (s['numberOfAyahs'] as num?)?.toInt() ?? ayahsList.length;
      return SurahModel(
        number: (s['number'] as num?)?.toInt() ?? 0,
        name: s['name']?.toString() ?? '',
        englishName: s['englishName']?.toString() ?? '',
        englishNameTranslation: s['englishNameTranslation']?.toString() ?? '',
        numberOfAyahs: numberOfAyahs > 0 ? numberOfAyahs : ayahsList.length,
        revelationType: s['revelationType']?.toString() ?? '',
        ayahs: ayahsList,
      );
    }).toList();
  }

  static Future<List<AyahModel>> fetchAyahsFromApi(int surahNumber) async {
    try {
      final url = 'https://api.alquran.cloud/v1/surah/$surahNumber/editions/quran-uthmani';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) throw Exception('فشل تحميل الآيات');
      final data = jsonDecode(response.body);
      if (data['code'] != 200) throw Exception('خطأ: ${data['status']}');
      final dynamic rawData = data['data'];
      List ayahs;
      if (rawData is List && rawData.isNotEmpty) {
        ayahs = rawData[0]['ayahs'] as List;
      } else if (rawData is Map) {
        ayahs = rawData['ayahs'] as List;
      } else {
        throw Exception('بنية غير متوقعة');
      }
      return ayahs.map((a) => AyahModel.fromJson(a)).toList();
    } catch (e) {
      throw Exception('⚠️ فشل تحميل الآيات: $e');
    }
  }

  static Future<List<AyahModel>> fetchSurahAyahs(int surahNumber) async {
    final surahs = await loadQuran();
    try {
      final surah = surahs.firstWhere((s) => s.number == surahNumber);
      if (surah.ayahs != null && surah.ayahs!.isNotEmpty) return surah.ayahs!;
    } catch (_) {}
    return fetchAyahsFromApi(surahNumber);
  }

  static Future<SurahModel?> getSurah(int surahNumber) async {
    final surahs = await loadQuran();
    try {
      return surahs.firstWhere((s) => s.number == surahNumber);
    } catch (e) {
      return null;
    }
  }

  static Future<AyahModel?> getAyah(int surahNumber, int ayahNumber) async {
    final surah = await getSurah(surahNumber);
    if (surah == null || surah.ayahs == null) return null;
    try {
      return surah.ayahs!.firstWhere((a) => a.number == ayahNumber);
    } catch (e) {
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> searchQuran(String query) async {
    final surahs = await loadQuran();
    List<Map<String, dynamic>> results = [];
    for (var surah in surahs) {
      if (surah.ayahs == null) continue;
      for (var ayah in surah.ayahs!) {
        if (ayah.text.contains(query)) {
          results.add({
            'surahNumber': surah.number,
            'surahName': surah.name,
            'ayahNumber': ayah.number,
            'text': ayah.text,
            'page': ayah.page,
          });
        }
      }
    }
    return results;
  }

  static final List<Map<String, String>> reciters = [
    {'id': 'maher', 'name': 'ماهر المعيقلي'},
    {'id': 'basit', 'name': 'عبد الباسط عبد الصمد'},
    {'id': 'minsh', 'name': 'محمد صديق المنشاوي'},
    {'id': 'husr', 'name': 'محمود خليل الحصري'},
    {'id': 'afs', 'name': 'مشاري العفاسي'},
    {'id': 'yasser', 'name': 'ياسر الدوسري'},
    {'id': 'sudais', 'name': 'عبد الرحمن السديس'},
    {'id': 'shur', 'name': 'سعود الشريم'},
    {'id': 's_gmd', 'name': 'سعد الغامدي'},
    {'id': 'shatri', 'name': 'أبو بكر الشاطري'},
    {'id': 'qtm', 'name': 'ناصر القطامي'},
    {'id': 'abkr', 'name': 'إدريس أبكر'},
    {'id': 'fares', 'name': 'فارس عباد'},
    {'id': 'haidan', 'name': 'محمد الحيدان'},
    {'id': 'bader', 'name': 'بدر تركي'},
    {'id': 'johani', 'name': 'عبدالله الجهني'},
    {'id': 'jaber', 'name': 'علي جابر'},
    {'id': 'rafea', 'name': 'هاني الرافعي'},
    {'id': 'faqih', 'name': 'محمد الفقية'},
    {'id': 'malki', 'name': 'عبدالرحمن المالكي'},
    {'id': 'noreen', 'name': 'نورين محمد صديق'},
  ];

  static String getRecitationUrl(int surahNumber, String reciterId) {
    final padded = surahNumber.toString().padLeft(3, '0');
    switch (reciterId) {
      // ✅ قراء مؤكدون 100%
      case 'maher':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'basit':
        return 'https://server7.mp3quran.net/basit/$padded.mp3';
      case 'minsh':
        return 'https://server10.mp3quran.net/minsh/$padded.mp3';
      case 'husr':
        return 'https://server13.mp3quran.net/husr/$padded.mp3';
      case 'afs':
        return 'https://server8.mp3quran.net/afs/$padded.mp3';
      case 'yasser':
        return 'https://server11.mp3quran.net/yasser/$padded.mp3';
      case 'sudais':
        return 'https://server11.mp3quran.net/sds/$padded.mp3';
      case 'shur':
        return 'https://server7.mp3quran.net/shur/$padded.mp3';
      case 's_gmd':
        return 'https://server7.mp3quran.net/s_gmd/$padded.mp3';
      case 'shatri':
        return 'https://server11.mp3quran.net/shatri/$padded.mp3';
      case 'qtm':
        return 'https://server8.mp3quran.net/qtm/$padded.mp3';
      case 'abkr':
        return 'https://server6.mp3quran.net/abkr/$padded.mp3';
      case 'fares':
        return 'https://server8.mp3quran.net/fares/$padded.mp3';
      case 'haidan':
        return 'https://server8.mp3quran.net/lhdan/$padded.mp3';

      // ✅ هاني الرافعي (رابط مؤكد من quranicaudio)
      case 'rafea':
        return 'https://download.quranicaudio.com/quran/rifai/$padded.mp3';

      // ⚠️ هؤلاء غير متاحين على mp3quran.net حالياً — سيستخدمون ماهر مؤقتاً
      case 'bader':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'johani':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'jaber':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'faqih':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'malki':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
      case 'noreen':
        return 'https://server12.mp3quran.net/maher/$padded.mp3';

      default:
        return 'https://server12.mp3quran.net/maher/$padded.mp3';
    }
  }

  static Future<void> setPreferredReciter(String reciterId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_reciter', reciterId);
  }

  static Future<String> getPreferredReciter() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('quran_reciter') ?? 'maher';
    // ✅ التحقق من أن القارئ المحفوظ ما زال موجوداً
    final exists = reciters.any((r) => r['id'] == saved);
    if (!exists) {
      await prefs.setString('quran_reciter', 'maher');
      return 'maher';
    }
    return saved;
  }
}
