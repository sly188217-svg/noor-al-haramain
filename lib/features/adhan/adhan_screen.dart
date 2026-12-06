import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/services/notification_service.dart';
import '../../core/widgets/sacred_luxury_ui.dart';

class AdhanScreen extends StatefulWidget {
  final String prayerName;
  final String prayerTime;
  final String cityName;
  final String muezzinName;
  final bool isIqamaOnly;

  const AdhanScreen({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.cityName,
    required this.muezzinName,
    this.isIqamaOnly = false,
  });

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  // ignore: unused_field
  String _errorMessage = "";

  String _getMuezzinDisplayName(String id) {
    final match = NotificationService.muezzins.firstWhere(
      (m) => m['file'] == id,
      orElse: () => {'name': id},
    );
    return match['name'] ?? id;
  }

  @override
  void initState() {
    super.initState();
    _playAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    try {
      String assetPath = widget.isIqamaOnly
          ? 'adhan/iqama.mp3'
          : 'adhan/raw/${widget.muezzinName}.mp3';
      await _audioPlayer.play(AssetSource(assetPath));
      if (mounted) setState(() => _isPlaying = true);
      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlaying = false);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _errorMessage = '⚠️ ملف الصوت غير موجود';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isIqamaOnly
        ? const Color(0xFF7A0B0B)
        : const Color(0xFF0A1128);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          Positioned(
            top: -50, right: -50,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: -50, left: -50,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  LuxuryPalette.goldPrimary.withValues(alpha: 0.1),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'لا إله إلا الله',
                        style: TextStyle(
                          color: LuxuryPalette.goldSoft.withValues(alpha: 0.8),
                          fontSize: 18,
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'اللهم صل على محمد',
                        style: TextStyle(
                          color: LuxuryPalette.goldSoft.withValues(alpha: 0.8),
                          fontSize: 18,
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      LuxuryPalette.goldPrimary.withValues(alpha: 0.3),
                      Colors.transparent,
                    ]),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: LuxuryPalette.goldPrimary, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: LuxuryPalette.goldPrimary.withValues(alpha: 0.5),
                          blurRadius: 30, spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.isIqamaOnly ? Icons.timer : Icons.mosque,
                      color: LuxuryPalette.goldSoft,
                      size: 80,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  widget.prayerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Amiri',
                    shadows: [
                      Shadow(color: LuxuryPalette.goldPrimary, blurRadius: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'المؤذن: ${_getMuezzinDisplayName(widget.muezzinName)}',
                  style: TextStyle(
                    color: LuxuryPalette.goldSoft.withValues(alpha: 0.9),
                    fontSize: 20,
                    fontFamily: 'Amiri',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.cityName} • ${widget.prayerTime}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.3)),
                  ),
                  child: const Text(
                    'إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.w600,
                      height: 1.8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 30, left: 20, right: 20),
                  child: Column(
                    children: [
                      if (_isPlaying)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: LuxuryPalette.goldPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'جاري التشغيل...',
                                style: TextStyle(
                                  color: LuxuryPalette.goldSoft,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _audioPlayer.stop();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close, size: 24),
                          label: const Text('إغلاق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LuxuryPalette.goldPrimary,
                            foregroundColor: LuxuryPalette.midnightTop,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 8,
                            shadowColor: LuxuryPalette.goldPrimary.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
