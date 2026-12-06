import 'package:quran_library/quran_library.dart';

class RecitationService {
  static bool _isInitialized = false;

  /// تهيئة محرك Zipformer (يعمل بدون إنترنت، ويحمل نموذج بحجم 73MB)
  static Future<void> initialize() async {
    if (_isInitialized) return;
    await Recitation.initZipformer();
    _isInitialized = true;
  }

  /// بدء جلسة تلاوة لسورة وآية محددة
  static RecitationSession? startSession({int suraIdx = 1, int ayaIdx = 1}) {
    if (!_isInitialized) return null;
    return Recitation.createSession(suraIdx: suraIdx, ayaIdx: ayaIdx);
  }
}
