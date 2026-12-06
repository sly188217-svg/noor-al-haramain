import 'package:flutter/material.dart';
import '../../core/widgets/sacred_luxury_ui.dart';

class LuxuryAdhanScreen extends StatefulWidget {
  final String prayerName;
  final String prayerTime;
  final String cityName;
  final String muezzinDisplayName;
  final bool isIqamaOnly;
  final String? backgroundAsset;
  final VoidCallback? onStopPressed;

  const LuxuryAdhanScreen({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.cityName,
    required this.muezzinDisplayName,
    this.isIqamaOnly = false,
    this.backgroundAsset = 'assets/images/backgrounds/makkah.webp',
    this.onStopPressed,
  });

  @override
  State<LuxuryAdhanScreen> createState() => _LuxuryAdhanScreenState();
}

class _LuxuryAdhanScreenState extends State<LuxuryAdhanScreen> {
  bool _isAudioActive = true;

  void _handleCloseOrStop() {
    setState(() => _isAudioActive = false);
    widget.onStopPressed?.call();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerTitle = widget.isIqamaOnly ? 'إقامة الصلاة' : 'نداء الصلاة';

    return SacredBackgroundScaffold(
      backgroundAsset: widget.backgroundAsset,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: LuxuryPalette.goldSoft),
          onPressed: _handleCloseOrStop,
        ),
        title: Text(
          headerTitle,
          style: const TextStyle(
            color: LuxuryPalette.goldSoft,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                if (widget.cityName.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: LuxuryPalette.goldPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: LuxuryPalette.goldPrimary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      widget.cityName,
                      style: const TextStyle(
                        color: LuxuryPalette.goldSoft,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Text(
                  widget.prayerName,
                  style: const TextStyle(
                    color: LuxuryPalette.textPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.prayerTime,
                  style: const TextStyle(
                    color: LuxuryPalette.goldPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),

            LuxuryGlassCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.mosque_rounded,
                    size: 42,
                    color: LuxuryPalette.goldSoft,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.muezzinDisplayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: LuxuryPalette.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isAudioActive ? 'جاري رفع النداء بخشوع...' : 'تم إيقاف الصوت',
                    style: const TextStyle(
                      color: LuxuryPalette.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AdhanWaveformVisualizer(isPlaying: _isAudioActive),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _handleCloseOrStop,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuxuryPalette.goldPrimary,
                  foregroundColor: LuxuryPalette.midnightTop,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
                icon: Icon(
                  _isAudioActive ? Icons.stop_rounded : Icons.check_rounded,
                ),
                label: Text(
                  _isAudioActive ? 'إيقاف الصوت وإغلاق' : 'إغلاق',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
