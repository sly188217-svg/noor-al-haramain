import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_library/quran_library.dart';
import 'package:noor_al_haramain_global/core/providers/language_provider.dart';
import 'package:noor_al_haramain_global/services/recitation_service.dart';
import 'package:noor_al_haramain_global/services/ai_assistant_service.dart';

class QuranRecitationScreen extends StatefulWidget {
  const QuranRecitationScreen({super.key});

  @override
  State<QuranRecitationScreen> createState() => _QuranRecitationScreenState();
}

class _QuranRecitationScreenState extends State<QuranRecitationScreen> {
  RecitationSession? _session;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  String _explanation = "";
  String _transcript = "";
  String _displayText = "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ";
  List<RecitationError> _errors = [];
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    RecitationService.initialize();
  }

  void _clearRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clearRecognizers();
    _session?.stop();
    super.dispose();
  }

  String _normalizeArabicForMatch(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll('ٱ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  String _getUserLanguageLabel(BuildContext context) {
    final code = context.read<LanguageProvider>().currentLang.toLowerCase();
    switch (code) {
      case 'ar':
        return 'Arabic';
      case 'en':
        return 'English';
      case 'ur':
        return 'Urdu';
      case 'tr':
        return 'Turkish';
      case 'id':
        return 'Indonesian';
      case 'fr':
        return 'French';
      case 'ms':
        return 'Malay';
      case 'bn':
        return 'Bengali';
      case 'ku':
        return 'Kurdish';
      default:
        return code;
    }
  }

  /// يجمع كل تفاصيل الأخطاء (حركات، تنوين، شدة، سكون، تجويد، نطق، تكرار)
  /// ليرسلها إلى الذكاء الاصطناعي ليشرحها بلغة المستخدم.
  String _buildDetailedErrorsReport(RecitationResult result) {
    if (result.errors.isEmpty) return "";
    final buffer = StringBuffer();

    for (int i = 0; i < result.errors.length; i++) {
      final err = result.errors[i];
      final word = (err.wordText != null && err.wordText!.trim().isNotEmpty)
          ? err.wordText!.trim()
          : "موضع رقم ${i + 1}";

      final rules = <String>{
        ...err.refTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...err.insertedTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...err.replacedTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...err.missingTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
      }.where((s) => s.trim().isNotEmpty).toList();

      buffer.writeln("الخطأ ${i + 1}:");
      buffer.writeln("  - الكلمة التي تحتها خط أحمر: $word");
      buffer.writeln("  - تصنيف المحرك (errorType): ${err.errorType}");
      buffer.writeln("  - نوع النطق (speechErrorType): ${err.speechErrorType}");
      buffer.writeln("  - وصف المحرك: ${err.description}");
      if (err.isWordRepeat) {
        buffer.writeln("  - ملاحظة: تكرار كلمة");
      }
      if (rules.isNotEmpty) {
        buffer.writeln("  - قواعد التجويد المرتبطة: ${rules.join('، ')}");
      }
      if (err.expectedPh != null || err.predictedPh != null) {
        buffer.writeln(
          "  - الفونيمات: المتوقع (${err.expectedPh ?? 'غير متوفر'}) | المسموع (${err.predictedPh ?? 'غير متوفر'})",
        );
      }
      if (err.expectedLen != null || err.predictedLen != null) {
        buffer.writeln(
          "  - عدد الحركات/الطول: المتوقع (${err.expectedLen ?? 'غير متوفر'}) | المسموع (${err.predictedLen ?? 'غير متوفر'})",
        );
      }
      if (err.uthmaniPos.length >= 2) {
        buffer.writeln("  - موضع الحروف في النص العثماني: [${err.uthmaniPos[0]}, ${err.uthmaniPos[1]}]");
      }
    }

    return buffer.toString();
  }

  List<RecitationError> _errorsForWord(String word) {
    final normTarget = _normalizeArabicForMatch(word);
    if (normTarget.isEmpty) return const [];
    return _errors.where((e) {
      if (e.wordText == null || e.wordText!.trim().isEmpty) return false;
      return _normalizeArabicForMatch(e.wordText!) == normTarget;
    }).toList();
  }

  void _showWordErrorsSheet(String word, List<RecitationError> wordErrors) {
    final details = wordErrors.map((e) {
      final rules = <String>{
        ...e.refTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...e.insertedTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...e.replacedTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
        ...e.missingTajweedRules.map((r) => r.nameAr.isNotEmpty ? r.nameAr : r.nameEn),
      }.where((s) => s.isNotEmpty).join('، ');

      return "• ${e.description}"
          "${rules.isNotEmpty ? ' ($rules)' : ''}"
          "${(e.expectedPh != null || e.predictedPh != null) ? '\n  الفونيمات: ${e.expectedPh ?? '-'} ← ${e.predictedPh ?? '-'}' : ''}";
    }).join('\n\n');

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C2541),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الكلمة: $word',
                style: const TextStyle(
                  color: Color(0xFFFF6B6B),
                  fontSize: 22,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                details,
                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startRecitation() async {
    _session = RecitationService.startSession(suraIdx: 1, ayaIdx: 1);
    if (_session == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'محرك التصحيح غير مهيأ بعد. انتظر قليلاً أو تحقق من الإنترنت لتنزيل النموذج.',
          ),
        ),
      );
      return;
    }
    await _session!.start();
    if (!mounted) return;
    setState(() {
      _isRecording = true;
      _explanation = "";
      _transcript = "";
      _errors = [];
    });
  }

  Future<void> _stopRecitation() async {
    if (_session == null) return;
    setState(() {
      _isRecording = false;
      _isAnalyzing = true;
    });

    await _session!.stop();

    final result = _session!.result.value;
    final phonemes = result?.predictedPhonemes ?? "";
    final uthmaniText = result?.uthmaniText?.trim();
    final userLanguage = _getUserLanguageLabel(context);

    if (!mounted) return;
    setState(() {
      _transcript = phonemes;
      if (uthmaniText != null && uthmaniText.isNotEmpty) {
        _displayText = uthmaniText;
      }
      _errors = result?.errors ?? [];
    });

    if (result != null && result.isFullyCorrect) {
      setState(() {
        _explanation = "أحسنت! التلاوة صحيحة تماماً ولا توجد أخطاء.";
        _isAnalyzing = false;
      });
      return;
    }

    final detailedReport = result != null ? _buildDetailedErrorsReport(result) : "";
    final combinedInput = detailedReport.isNotEmpty
        ? "الفونيمات المسموعة: $phonemes\n\nتقرير جميع الأخطاء المكتشفة:\n$detailedReport"
        : phonemes;

    if (combinedInput.trim().isNotEmpty && _displayText.isNotEmpty) {
      final aiResponse = await AiAssistantService.explainMistake(
        transcript: combinedInput,
        uthmaniText: _displayText,
        language: userLanguage,
      );
      if (!mounted) return;
      setState(() {
        _explanation = aiResponse;
        _isAnalyzing = false;
      });
    } else {
      setState(() {
        _explanation = "لم نتمكن من سماع التلاوة بوضوح. حاول مرة أخرى.";
        _isAnalyzing = false;
      });
    }
  }

  List<InlineSpan> _buildHighlightedVerseSpans() {
    _clearRecognizers();
    final words = _displayText.split(' ');
    final spans = <InlineSpan>[];

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final wordErrors = _errorsForWord(word);
      final isWrong = wordErrors.isNotEmpty;

      TapGestureRecognizer? recognizer;
      if (isWrong) {
        recognizer = TapGestureRecognizer()
          ..onTap = () => _showWordErrorsSheet(word, wordErrors);
        _recognizers.add(recognizer);
      }

      spans.add(
        TextSpan(
          text: word,
          recognizer: recognizer,
          style: TextStyle(
            color: isWrong ? const Color(0xFFFF6B6B) : Colors.white,
            fontSize: 24,
            fontFamily: 'Amiri',
            decoration: isWrong ? TextDecoration.underline : TextDecoration.none,
            decorationColor: Colors.redAccent,
            decorationThickness: 2.5,
            backgroundColor:
                isWrong ? Colors.red.withValues(alpha: 0.18) : Colors.transparent,
          ),
        ),
      );

      if (i < words.length - 1) {
        spans.add(
          const TextSpan(
            text: ' ',
            style: TextStyle(fontSize: 24, fontFamily: 'Amiri'),
          ),
        );
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B132B),
      appBar: AppBar(
        title: const Text('التصحيح الذكي (Offline + AI)'),
        backgroundColor: const Color(0xFF1C2541),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2541),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF4A90E2).withValues(alpha: 0.3),
                ),
              ),
              child: RichText(
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                text: TextSpan(children: _buildHighlightedVerseSpans()),
              ),
            ),
            const SizedBox(height: 28),
            IconButton(
              iconSize: 86,
              onPressed: _isRecording ? _stopRecitation : _startRecitation,
              icon: Icon(
                _isRecording ? Icons.stop_circle : Icons.mic,
                color: _isRecording ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 14),
            if (_isAnalyzing)
              const Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFF4A90E2)),
                  SizedBox(height: 10),
                  Text(
                    'جاري تحليل جميع الحركات والأخطاء وشرحها...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            if (_transcript.isNotEmpty && !_isAnalyzing) ...[
              const SizedBox(height: 6),
              Text(
                'الفونيمات المسموعة: $_transcript',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: _explanation.isEmpty
                  ? const Center(
                      child: Text(
                        'اضغط على الميكروفون وابدأ التلاوة',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C2541),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.auto_awesome, color: Colors.orange),
                                SizedBox(width: 8),
                                Text(
                                  'شرح الأخطاء التي تحتها خط أحمر:',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _explanation,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                height: 1.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
