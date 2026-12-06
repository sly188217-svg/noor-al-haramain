import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:noor_al_haramain_global/services/ai_assistant_service.dart';
import 'package:noor_al_haramain_global/core/services/premium_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  bool _isListening = false;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _messages.add({
      "role": "assistant",
      "content":
          "أهلاً بك في مساعد نور الحرمين. أنا هنا للإجابة عن أسئلتك الشرعية. تفضل بالسؤال."
    });
    _checkPremiumStatus();
  }

  Future<void> _checkPremiumStatus() async {
    // التحقق من حالة الاشتراك عند فتح الشاشة
    final isPrem = await PremiumService.checkPremiumStatus();
    if (mounted) {
      setState(() => _isPremium = isPrem);
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "content": text});
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    final reply = await AiAssistantService.askQuestion(
      userMessage: text,
      chatHistory: _messages.sublist(0, _messages.length - 1),
      userName: "المستخدم",
    );

    setState(() {
      _messages.add({"role": "assistant", "content": reply});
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
    // إذا لم يكن مشتركاً، اظهر رسالة واطلب الاشتراك
    if (!_isPremium) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'عذراً، الإدخال الصوتي متاح للمشتركين فقط. يرجى الاشتراك في النسخة المميزة.'),
          backgroundColor: Colors.orange,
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
          onResult: (val) =>
              setState(() => _controller.text = val.recognizedWords),
          localeId: 'ar_SA',
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _speak(String text) async {
    await _flutterTts.setLanguage("ar-SA");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B132B),
      appBar: AppBar(
        title: const Text('المساعد الذكي'),
        backgroundColor: const Color(0xFF1C2541),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF4A90E2)
                          : const Color(0xFF1C2541),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['content']!,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                        if (!isUser) ...[
                          const SizedBox(height: 8),
                          IconButton(
                            icon: const Icon(Icons.volume_up,
                                color: Colors.white70),
                            onPressed: () => _speak(msg['content']!),
                          )
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(color: Colors.blue),
          Container(
            padding: const EdgeInsets.all(8),
            color: const Color(0xFF1C2541),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening
                        ? Colors.red
                        : (_isPremium ? Colors.white : Colors.grey),
                  ),
                  onPressed: _listen,
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => _sendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
