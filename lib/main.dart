import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:audio_service/audio_service.dart';

import 'core/providers/language_provider.dart';
import 'core/services/notification_service.dart';
import 'core/services/periodic_azkar_service.dart';
import 'core/services/premium_service.dart';
import 'core/services/security_service.dart';
import 'core/services/audio_handler.dart';
import 'features/adhan/adhan_screen.dart';
import 'features/security/security_block_screen.dart';
import 'screens/splash_screen.dart';
import 'firebase_options.dart';
import 'services/quran_recitation_service.dart';
import 'core/theme/app_theme.dart'; // ✅ الثيم الجديد

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await dotenv.load(fileName: 'assets/.env'); } catch (e) { debugPrint('$e'); }
  
  SecurityReport? securityReport;
  try { securityReport = await SecurityService.runFullCheck(); } catch (e) { debugPrint('$e'); }
  if (securityReport != null && !securityReport.isSafe && !kDebugMode) {
    runApp(SecurityBlockApp(issues: securityReport.issues));
    return;
  }

  try { await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform); } catch (e) { debugPrint('$e'); }
  try { if (FirebaseAuth.instance.currentUser == null) await FirebaseAuth.instance.signInAnonymously(); } catch (e) { debugPrint('$e'); }
  try { await FirebaseAppCheck.instance.activate(androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity, appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck); } catch (e) { debugPrint('$e'); }
  try { await PremiumService.initialize(); } catch (e) { debugPrint('$e'); }
  try { await NotificationService.initialize(); } catch (e) { debugPrint('$e'); }
  try { await PeriodicAzkarService.start(); } catch (e) { debugPrint('$e'); }
  try {
    await AudioService.init(
      builder: () => QuranAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.apexsec.noor_al_haramain_global.channel.audio',
        androidNotificationChannelName: 'تشغيل القرآن الكريم',
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (e) { debugPrint('$e'); }
  try { await QuranRecitationService.initialize(); } catch (e) { debugPrint('$e'); }

  String? initialPayload;
  try { initialPayload = await NotificationService.getLaunchPayload(); } catch (e) { debugPrint('$e'); }

  ErrorWidget.builder = (details) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          backgroundColor: AppTheme.bgDark,
          body: Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('حدث خطأ غير متوقع', style: const TextStyle(color: Colors.white)))),
        ),
      );

  runApp(MyApp(initialPayload: initialPayload));
}

class MyApp extends StatefulWidget {
  final String? initialPayload;
  const MyApp({super.key, this.initialPayload});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    if (widget.initialPayload != null && widget.initialPayload!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handlePayload(widget.initialPayload!));
    }
  }

  void _handlePayload(String payload) {
    try {
      final parts = payload.split('|');
      if (parts.length < 5) return;
      navigatorKey.currentState?.pushNamed('/adhan', arguments: {
        'prayerName': parts[1], 'prayerTime': parts[2], 'cityName': parts[3], 'muezzinName': parts[4], 'isIqamaOnly': parts[0] == 'إقامة',
      });
    } catch (e) { debugPrint('$e'); }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: MaterialApp(
        title: 'نور الحرمين',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: AppTheme.darkTheme, // ✅ تطبيق الثيم الموحد هنا
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
        locale: const Locale('ar', 'SA'),
        routes: {
          '/adhan': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
            return AdhanScreen(
              prayerName: args?['prayerName'] ?? 'الصلاة', prayerTime: args?['prayerTime'] ?? '--:--',
              cityName: args?['cityName'] ?? '', muezzinName: args?['muezzinName'] ?? '', isIqamaOnly: args?['isIqamaOnly'] == true,
            );
          },
        },
        home: const SplashScreen(),
      ),
    );
  }
}

class SecurityBlockApp extends StatelessWidget {
  final List<String> issues;
  const SecurityBlockApp({super.key, required this.issues});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: SecurityBlockScreen(issues: issues),
    );
  }
}
