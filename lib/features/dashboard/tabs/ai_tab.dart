import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:noor_al_haramain_global/core/providers/language_provider.dart';
import 'package:noor_al_haramain_global/core/services/premium_service.dart';
import 'package:noor_al_haramain_global/core/widgets/sacred_luxury_ui.dart';
import 'package:noor_al_haramain_global/services/ai_assistant_service.dart';
import 'package:noor_al_haramain_global/services/daily_usage_service.dart';
import 'package:noor_al_haramain_global/screens/recitation_screen.dart';
import 'package:noor_al_haramain_global/features/quran/read_with_me_screen.dart';
import 'package:noor_al_haramain_global/features/quran/services/quran_service.dart';
import 'package:noor_al_haramain_global/features/quran/models/surah_model.dart';

class AiTab extends StatefulWidget {
  const AiTab({super.key});
  @override
  State<AiTab> createState() => _AiTabState();
}

class _AiTabState extends State<AiTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isPremium = false;
  bool _isLoadingPremium = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkPremium();
  }

  Future<void> _checkPremium() async {
    final isPrem = await PremiumService.checkPremiumStatus();
    if (mounted) {
      setState(() {
        _isPremium = isPrem;
        _isLoadingPremium = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().currentLang;
    final isArabic = lang == 'ar';

    if (_isLoadingPremium) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [LuxuryPalette.midnightTop, LuxuryPalette.midnightBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: LuxuryPalette.goldPrimary),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [LuxuryPalette.midnightTop, LuxuryPalette.midnightBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0E192E).withValues(alpha: 0.9),
              border: Border(
                bottom: BorderSide(
                  color: LuxuryPalette.goldPrimary.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: LuxuryPalette.goldPrimary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: LuxuryPalette.goldPrimary.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: LuxuryPalette.goldSoft,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isArabic
                            ? 'المساعد الذكي "المرشد"'
                            : 'Al-Murshid Assistant',
                        style: const TextStyle(
                          color: LuxuryPalette.goldSoft,
                          fontSize: 18,
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  indicatorColor: LuxuryPalette.goldPrimary,
                  indicatorWeight: 2.5,
                  labelColor: LuxuryPalette.goldSoft,
                  unselectedLabelColor: LuxuryPalette.textMuted,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                  isScrollable: true,
                  tabs: [
                    Tab(text: isArabic ? '📖 تلاوة وتصحيح' : '📖 Recite'),
                    Tab(text: isArabic ? '🎙️ اقرأ معي' : '🎙️ Read with Me'),
                    Tab(text: isArabic ? '💬 محادثة' : '💬 Chat'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _RecitationWrapper(isPremium: _isPremium, isArabic: isArabic),
                _ReadWithMeTab(isArabic: isArabic, isPremium: _isPremium),
                _ChatTab(isArabic: isArabic, isPremium: _isPremium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildUsageBanner({
  required IconData icon,
  required String text,
  required Color accentColor,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFF0E192E).withValues(alpha: 0.85),
      border: Border(
        bottom: BorderSide(color: accentColor.withValues(alpha: 0.25)),
      ),
    ),
    child: Row(
      children: [
        Icon(icon, color: accentColor, size: 16),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: accentColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════
// 1️ التصحيح (يستهلك حد يومي)
// ═══════════════════════════════════════════════════════════
class _RecitationWrapper extends StatefulWidget {
  final bool isPremium;
  final bool isArabic;
  const _RecitationWrapper({required this.isPremium, required this.isArabic});
  @override
  State<_RecitationWrapper> createState() => _RecitationWrapperState();
}

class _RecitationWrapperState extends State<_RecitationWrapper> {
  int _remaining = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLimit();
  }

  Future<void> _loadLimit() async {
    if (widget.isPremium) {
      setState(() {
        _isLoading = false;
        _remaining = 99;
      });
      return;
    }
    final rem = await DailyUsageService.getRemainingUses('recitation');
    if (mounted) {
      setState(() {
        _remaining = rem;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: LuxuryPalette.goldPrimary),
      );
    }
    if (!widget.isPremium && _remaining <= 0) {
      return _buildLimitReached(
          context, widget.isArabic, 'التلاوة والتصحيح', _loadLimit);
    }
    return Column(
      children: [
        if (!widget.isPremium)
          _buildUsageBanner(
            icon: Icons.auto_stories_rounded,
            text: 'متبقي لك اليوم: $_remaining استخدام',
            accentColor: LuxuryPalette.goldSoft,
          ),
        const Expanded(child: QuranRecitationScreen()),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 2️ اقرأ معي (يستهلك حد يومي + ترجمة)
// ═══════════════════════════════════════════════════════════
class _ReadWithMeTab extends StatefulWidget {
  final bool isArabic;
  final bool isPremium;
  const _ReadWithMeTab({required this.isArabic, required this.isPremium});
  @override
  State<_ReadWithMeTab> createState() => _ReadWithMeTabState();
}

class _ReadWithMeTabState extends State<_ReadWithMeTab> {
  bool _isLoadingSurahs = true;
  List<SurahModel> _surahs = [];
  List<SurahModel> _filteredSurahs = [];
  final TextEditingController _searchController = TextEditingController();
  int _remaining = 0;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
    _loadLimit();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLimit() async {
    if (widget.isPremium) {
      setState(() => _remaining = 99);
      return;
    }
    final rem = await DailyUsageService.getRemainingUses('read_with_me');
    if (mounted) setState(() => _remaining = rem);
  }

  Future<void> _loadSurahs() async {
    try {
      final surahs = await QuranService.loadQuran();
      if (!mounted) return;
      setState(() {
        _surahs = surahs;
        _filteredSurahs = surahs;
        _isLoadingSurahs = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoadingSurahs = false);
    }
  }

  void _filterSurahs(String query) {
    if (query.trim().isEmpty) {
      setState(() => _filteredSurahs = _surahs);
      return;
    }
    final q = query.trim();
    setState(() {
      _filteredSurahs = _surahs
          .where((s) => s.name.contains(q) || s.number.toString() == q)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPremium && _remaining <= 0) {
      return _buildLimitReached(
          context, widget.isArabic, 'اقرأ معي', _loadLimit);
    }

    return Column(
      children: [
        if (!widget.isPremium)
          _buildUsageBanner(
            icon: Icons.mic_rounded,
            text: 'متبقي لك اليوم: $_remaining استخدام',
            accentColor: LuxuryPalette.goldSoft,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: LuxuryGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSurahs,
              style: const TextStyle(color: LuxuryPalette.textPrimary),
              decoration: const InputDecoration(
                hintText: '🔍 ابحث عن سورة...',
                hintStyle: TextStyle(color: LuxuryPalette.textMuted),
                prefixIcon:
                    Icon(Icons.search_rounded, color: LuxuryPalette.goldPrimary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        Expanded(
          child: _isLoadingSurahs
              ? const Center(
                  child: CircularProgressIndicator(
                      color: LuxuryPalette.goldPrimary),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: _filteredSurahs.length,
                  itemBuilder: (context, index) {
                    final surah = _filteredSurahs[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: LuxuryGlassCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () async {
                            if (!widget.isPremium) {
                              final allowed =
                                  await DailyUsageService.consumeUse(
                                      'read_with_me');
                              if (!allowed) {
                                _loadLimit();
                                return;
                              }
                              _loadLimit();
                            }
                            if (!context.mounted) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ReadWithMeScreen(surahNumber: surah.number),
                              ),
                            );
                          },
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: LuxuryPalette.goldPrimary
                                  .withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: LuxuryPalette.goldPrimary
                                      .withValues(alpha: 0.7)),
                            ),
                            child: Center(
                              child: Text(
                                '${surah.number}',
                                style: const TextStyle(
                                  color: LuxuryPalette.goldSoft,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            surah.name,
                            style: const TextStyle(
                              color: LuxuryPalette.textPrimary,
                              fontSize: 17,
                              fontFamily: 'Amiri',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${surah.numberOfAyahs} آية',
                            style: const TextStyle(
                              color: LuxuryPalette.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: LuxuryPalette.goldPrimary,
                            size: 16,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 3️ المحادثة (يستهلك حد يومي)
// ═══════════════════════════════════════════════════════════
class _ChatTab extends StatefulWidget {
  final bool isArabic;
  final bool isPremium;
  const _ChatTab({required this.isArabic, required this.isPremium});
  @override
  State<_ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<_ChatTab> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  bool _isListening = false;
  int _remaining = 0;

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadLimit();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("ar-SA");
  }

  Future<void> _loadLimit() async {
    if (widget.isPremium) {
      setState(() => _remaining = 99);
      return;
    }
    final rem = await DailyUsageService.getRemainingUses('chat');
    if (mounted) setState(() => _remaining = rem);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    if (!widget.isPremium && _remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'لقد استنفدت استخداماتك اليومية (2). يرجى الاشتراك للمتابعة.'),
          backgroundColor: Color(0xFF0E192E),
        ),
      );
      return;
    }

    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    final reply = await AiAssistantService.askQuestion(
      userMessage: text,
      chatHistory: _messages.sublist(0, _messages.length - 1),
      userName: "المستخدم",
    );

    if (!widget.isPremium) {
      await DailyUsageService.consumeUse('chat');
      await _loadLimit();
    }

    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'assistant', 'content': reply});
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _listen() async {
    if (!widget.isPremium) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الإدخال الصوتي متاح للمشتركين فقط.'),
          backgroundColor: Color(0xFF0E192E),
        ),
      );
      return;
    }
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => setState(() => _isListening = val == 'listening'),
        onError: (val) => setState(() => _isListening = false),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() => _controller.text = val.recognizedWords),
          listenOptions: stt.SpeechListenOptions(localeId: 'ar_SA'),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _speak(String text) async {
    await _flutterTts.setLanguage("ar-SA");
    await _flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!widget.isPremium)
          _buildUsageBanner(
            icon: Icons.chat_bubble_outline_rounded,
            text: 'متبقي: $_remaining أسئلة',
            accentColor: LuxuryPalette.goldSoft,
          ),
        if (widget.isPremium)
          _buildUsageBanner(
            icon: Icons.workspace_premium_rounded,
            text: 'مشترك مميز: أسئلة غير محدودة',
            accentColor: LuxuryPalette.goldPrimary,
          ),
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: LuxuryPalette.goldPrimary,
                        size: 58,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.isArabic
                            ? '👋 اسأل المرشد أي سؤال ديني'
                            : '👋 Ask Al-Murshid',
                        style: const TextStyle(
                          color: LuxuryPalette.textMuted,
                          fontSize: 16,
                          fontFamily: 'Amiri',
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final m = _messages[index];
                    final isUser = m['role'] == 'user';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.82,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isUser
                                ? LuxuryPalette.goldPrimary
                                    .withValues(alpha: 0.16)
                                : const Color(0xFF0E192E).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isUser
                                  ? LuxuryPalette.goldPrimary
                                      .withValues(alpha: 0.65)
                                  : LuxuryPalette.goldPrimary
                                      .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m['content']!,
                                style: TextStyle(
                                  color: isUser
                                      ? LuxuryPalette.textPrimary
                                      : LuxuryPalette.goldSoft,
                                  fontSize: 15,
                                  height: 1.65,
                                  fontFamily: isUser ? null : 'Amiri',
                                ),
                                textAlign:
                                    isUser ? TextAlign.right : TextAlign.left,
                              ),
                              if (!isUser) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => _speak(m['content']!),
                                  child: const Icon(
                                    Icons.volume_up_rounded,
                                    color: LuxuryPalette.goldPrimary,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (_isLoading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: LuxuryPalette.goldPrimary,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.isArabic
                      ? 'المرشد يكتب...'
                      : 'Al-Murshid is typing...',
                  style: const TextStyle(
                      color: LuxuryPalette.textMuted, fontSize: 13.5),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0E192E),
            border: Border(
              top: BorderSide(
                color: LuxuryPalette.goldPrimary.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  color: _isListening
                      ? Colors.redAccent
                      : (widget.isPremium
                          ? LuxuryPalette.goldSoft
                          : LuxuryPalette.textMuted),
                ),
                onPressed: _listen,
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: LuxuryPalette.midnightTop,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: LuxuryPalette.goldPrimary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: LuxuryPalette.textPrimary),
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: widget.isArabic
                          ? 'اكتب سؤالك هنا...'
                          : 'Type your question...',
                      hintStyle:
                          const TextStyle(color: LuxuryPalette.textMuted),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        LuxuryPalette.goldSoft,
                        LuxuryPalette.goldPrimary,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: LuxuryPalette.midnightTop,
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🛑 واجهة "تم استنفاد الحد" (تظهر لغير المشتركين)
// ═══════════════════════════════════════════════════════════
Widget _buildLimitReached(
  BuildContext context,
  bool isArabic,
  String featureName,
  VoidCallback onRetry,
) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(22.0),
      child: LuxuryGlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_clock_rounded,
              color: LuxuryPalette.goldPrimary,
              size: 56,
            ),
            const SizedBox(height: 14),
            Text(
              isArabic
                  ? 'لقد استنفدت استخداماتك اليومية (2)'
                  : 'You have reached your daily limit (2)',
              style: const TextStyle(
                color: LuxuryPalette.goldSoft,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              isArabic
                  ? 'ميزة "$featureName" متاحة مرتين يومياً للمستخدمين المجانيين. اشترك الآن للاستخدام غير المحدود.'
                  : '"$featureName" is available 2 times/day for free users. Subscribe now for unlimited access.',
              style: const TextStyle(
                  color: LuxuryPalette.textMuted, fontSize: 13.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuxuryPalette.goldPrimary,
                foregroundColor: LuxuryPalette.midnightTop,
                padding:
                    const EdgeInsets.symmetric(horizontal: 34, vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('جاري فتح شاشة الاشتراك...')),
                );
              },
              child: Text(
                isArabic ? 'اشترك الآن' : 'Subscribe Now',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
