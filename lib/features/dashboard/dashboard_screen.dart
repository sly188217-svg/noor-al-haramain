import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/language_provider.dart';
import '../../core/services/background_service.dart';
import '../../core/services/translation_service.dart';
import '../../core/widgets/sacred_luxury_ui.dart';
import '../../widgets/saudi_flag.dart';
import 'tabs/prayer_tab.dart';
import 'tabs/quran_tab.dart';
import 'tabs/library_tab.dart';
import 'tabs/azkar_tab.dart';
import 'tabs/ai_tab.dart';
import 'tabs/settings_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ignore: unused_field
  String _userName = "مستخدم";
  // ignore: unused_field
  String _userCity = "مكة المكرمة";
  int _currentIndex = 0;
  int _currentBackground = 0;

  static const Color _bg = LuxuryPalette.midnightTop;
  static const Color _surface = Color(0xFF0F1B33);
  static const Color _surfaceDark = Color(0xFF070E1C);
  static const Color _gold = LuxuryPalette.goldPrimary;
  static const Color _goldSoft = LuxuryPalette.goldSoft;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadBackground();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('user_name') ?? 'مستخدم';
      _userCity = prefs.getString('user_city') ?? 'مكة المكرمة';
    });
  }

  Future<void> _loadBackground() async {
    final index = await BackgroundService.getCurrentIndex();
    if (mounted) setState(() => _currentBackground = index);
  }

  void _onTabSelected(int index) {
    if (!mounted) return;
    setState(() => _currentIndex = index);
    _loadBackground();
    _loadUserData();
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return const PrayerTab();
      case 1:
        return const QuranTab();
      case 2:
        return const LibraryTab();
      case 3:
        return const AzkarTab();
      case 4:
        return const AiTab();
      case 5:
        return const SettingsTab();
      default:
        return const PrayerTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().currentLang;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: _bg,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(78 + topPadding),
        child: _buildCustomAppBar(),
      ),
      body: BackgroundService.buildBackground(
        index: _currentBackground,
        child: _buildCurrentTab(),
      ),
      bottomNavigationBar: _buildBottomNav(lang),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_surface, _surfaceDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          bottom: BorderSide(color: _gold.withValues(alpha: 0.45), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _buildAppLogo(),
                const SizedBox(width: 10),
                _buildAppName(),
                const Spacer(),
                _buildApexSecLogo(),
                const SizedBox(width: 8),
                const SaudiFlag(
                  height: 40,
                  width: 58,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppLogo() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFF1A2A4A), _bg],
          stops: [0.2, 1.0],
        ),
        border: Border.all(color: _gold, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: _gold.withValues(alpha: 0.25),
            blurRadius: 12,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.mosque_rounded, color: _goldSoft, size: 28),
      ),
    );
  }

  Widget _buildAppName() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'نور الحرمين',
          style: TextStyle(
            color: _goldSoft,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Amiri',
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Container(
              width: 14,
              height: 1.5,
              color: _gold.withValues(alpha: 0.75),
            ),
            const SizedBox(width: 6),
            const Text(
              'NOOR AL-HARAMAIN',
              style: TextStyle(
                color: LuxuryPalette.textMuted,
                fontSize: 7.5,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApexSecLogo() {
    return Container(
      width: 84,
      height: 54,
      decoration: BoxDecoration(
        color: LuxuryPalette.midnightBottom,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _gold.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Image.asset(
            'assets/icon/apexsec_logo.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(Icons.shield_rounded, color: _goldSoft, size: 24),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(String lang) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_surface, _surfaceDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          top: BorderSide(color: _gold.withValues(alpha: 0.4), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        selectedItemColor: _goldSoft,
        unselectedItemColor: LuxuryPalette.textMuted.withValues(alpha: 0.55),
        selectedFontSize: 10.5,
        unselectedFontSize: 9.5,
        elevation: 0,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: [
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.access_time_rounded, 0),
            activeIcon: _buildLuxuryIcon(Icons.access_time_rounded, 0, active: true),
            label: TranslationService.getText(lang, 'nav_prayer'),
          ),
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.menu_book_rounded, 1),
            activeIcon: _buildLuxuryIcon(Icons.menu_book_rounded, 1, active: true),
            label: TranslationService.getText(lang, 'nav_quran'),
          ),
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.library_books_rounded, 2),
            activeIcon: _buildLuxuryIcon(Icons.library_books_rounded, 2, active: true),
            label: TranslationService.getText(lang, 'nav_library'),
          ),
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.live_tv_rounded, 3),
            activeIcon: _buildLuxuryIcon(Icons.live_tv_rounded, 3, active: true),
            label: TranslationService.getText(lang, 'nav_azkar'),
          ),
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.bolt_rounded, 4),
            activeIcon: _buildLuxuryIcon(Icons.bolt_rounded, 4, active: true),
            label: TranslationService.getText(lang, 'nav_ai'),
          ),
          BottomNavigationBarItem(
            icon: _buildLuxuryIcon(Icons.settings_rounded, 5),
            activeIcon: _buildLuxuryIcon(Icons.settings_rounded, 5, active: true),
            label: TranslationService.getText(lang, 'nav_settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildLuxuryIcon(IconData icon, int index, {bool active = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: active
            ? LinearGradient(
                colors: [
                  _gold.withValues(alpha: 0.28),
                  _gold.withValues(alpha: 0.12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(12),
        border: active
            ? Border.all(color: _gold.withValues(alpha: 0.65), width: 1)
            : null,
      ),
      child: Icon(
        icon,
        size: active ? 23 : 21,
        color: active ? _goldSoft : LuxuryPalette.textMuted.withValues(alpha: 0.65),
      ),
    );
  }
}
