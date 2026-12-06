import 'package:quran_library/quran_library.dart';

class QuranRecitationService {
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    await Recitation.initZipformer();
    _isInitialized = true;
  }

  static RecitationSession? startSession({int suraIdx = 1, int ayaIdx = 1}) {
    if (!_isInitialized) return null;
    return Recitation.createSession(suraIdx: suraIdx, ayaIdx: ayaIdx);
  }
}
