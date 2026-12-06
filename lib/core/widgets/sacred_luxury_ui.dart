import 'dart:math' as math;
import 'package:flutter/material.dart';

class LuxuryPalette {
  static const Color midnightTop = Color(0xFF060B17);
  static const Color midnightBottom = Color(0xFF0D182E);
  static const Color surfaceCard = Color(0xCC111C33);
  static const Color goldPrimary = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0xFFEBD27D);
  static const Color textPrimary = Color(0xFFF8F6F0);
  static const Color textMuted = Color(0xFFB7C2D6);
}

class SacredBackgroundScaffold extends StatelessWidget {
  final Widget child;
  final String? backgroundAsset;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;

  const SacredBackgroundScaffold({
    super.key,
    required this.child,
    this.backgroundAsset,
    this.appBar,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: LuxuryPalette.midnightTop,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  LuxuryPalette.midnightTop,
                  LuxuryPalette.midnightBottom,
                  Color(0xFF081020),
                ],
              ),
            ),
          ),
          if (backgroundAsset != null && backgroundAsset!.isNotEmpty)
            Opacity(
              opacity: 0.34,
              child: Image.asset(
                backgroundAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  LuxuryPalette.midnightTop.withValues(alpha: 0.78),
                  Colors.black.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
          Positioned(
            top: -90,
            left: -40,
            right: -40,
            child: IgnorePointer(
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      LuxuryPalette.goldPrimary.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class LuxuryGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const LuxuryGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: LuxuryPalette.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: LuxuryPalette.goldPrimary.withValues(alpha: 0.32),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AdhanWaveformVisualizer extends StatefulWidget {
  final bool isPlaying;
  final Color accentColor;

  const AdhanWaveformVisualizer({
    super.key,
    required this.isPlaying,
    this.accentColor = LuxuryPalette.goldPrimary,
  });

  @override
  State<AdhanWaveformVisualizer> createState() => _AdhanWaveformVisualizerState();
}

class _AdhanWaveformVisualizerState extends State<AdhanWaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AdhanWaveformVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const int barCount = 19;
    return SizedBox(
      height: 76,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(barCount, (index) {
              final centerDistance = (index - (barCount ~/ 2)).abs() / (barCount / 2);
              final envelope = (1.0 - (centerDistance * 0.65)).clamp(0.25, 1.0);
              final phase = _controller.value * 2 * math.pi + index * 0.45;
              final wave = widget.isPlaying
                  ? (0.5 + 0.5 * math.sin(phase)) * envelope
                  : 0.18 * envelope;
              final barHeight = (12 + wave * 54).clamp(10.0, 68.0);

              return Container(
                width: 4.5,
                height: barHeight,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      widget.accentColor.withValues(alpha: 0.45),
                      LuxuryPalette.goldSoft,
                    ],
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
