import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models/surah_model.dart';

class QuranSurahDetail extends StatefulWidget {
  final SurahModel surah;

  const QuranSurahDetail({super.key, required this.surah});

  @override
  State<QuranSurahDetail> createState() => _QuranSurahDetailState();
}

class _QuranSurahDetailState extends State<QuranSurahDetail> {
  List<dynamic> _ayahs = [];
  String _fullSurahText = "";
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchSurah();
  }

  Future<void> _fetchSurah() async {
    try {
      final url = 'https://api.alquran.cloud/v1/surah/${widget.surah.number}';
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final ayahs = data['data']['ayahs'] as List<dynamic>;

        // ✅ دمج كل الآيات في نص واحد متكامل مع علامة الآية (۝)
        StringBuffer sb = StringBuffer();
        for (var ayah in ayahs) {
          String text = ayah['text'].toString();
          // إزالة البسملة من أول آية إذا كانت السورة ليست الفاتحة والتوبة
          if (ayah['numberInSurah'] == 1 &&
              widget.surah.number != 1 &&
              widget.surah.number != 9) {
            text = text
                .replaceFirst('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', '')
                .trim();
          }
          sb.write('$text ۝ ');
        }

        if (mounted) {
          setState(() {
            _ayahs = ayahs;
            _fullSurahText = sb.toString();
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'فشل تحميل السورة';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'خطأ في الاتصال: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ayahs.isNotEmpty) {
      debugPrint('Ayahs count: ${_ayahs.length}');
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0B132B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C2541),
        title: Text(widget.surah.name,
            style: const TextStyle(
                fontFamily: 'Amiri', color: Colors.white, fontSize: 22)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A90E2)))
          : _error.isNotEmpty
              ? Center(
                  child:
                      Text(_error, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C2541),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color:
                              const Color(0xFF4A90E2).withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ✅ نص السورة كاملاً (سطر كامل ومرتب)
                        Text(
                          _fullSurahText,
                          textAlign:
                              TextAlign.justify, // ✅ هذا يجعل النص سطراً كاملاً
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 26,
                            height: 2.6, // ✅ مسافة مريحة بين الأسطر
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
