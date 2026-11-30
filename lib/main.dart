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

ThemeData _buildDarkTheme() {
  return ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: const Color(0xFF0B132B),
    canvasColor: const Color(0xFF0B132B),
    cardColor: const Color(0xFF1C2541),
    dividerColor: Colors.white12,
    fontFamily: 'Amiri',
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4A90E2),
      secondary: Color(0xFF2E5C8A),
      surface: Color(0xFF1C2541),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1C2541),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    bottomSheetTheme:
        const BottomSheetThemeData(backgroundColor: Color(0xFF1C2541)),
    dialogTheme:
        const DialogThemeData(backgroundColor: Color(0xFF1C2541)),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white),
      bodySmall: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white),
      titleSmall: TextStyle(color: Colors.white70),
    ),
    iconTheme: const IconThemeData(color: Colors.white),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ---------- .env ----------
  try {
    await dotenv.load(fileName: 'assets/.env');
  } catch (e, stack) {
    debugPrint('⚠️ dotenv load failed: $e\n$stack');
  }

  // ---------- Security check ----------
  SecurityReport? securityReport;
  try {
    securityReport = await SecurityService.runFullCheck();
  } catch (e, stack) {
    debugPrint('⚠️ SecurityService.runFullCheck failed: $e\n$stack');
  }
  if (securityReport != null && !securityReport.isSafe && !kDebugMode) {
    runApp(SecurityBlockApp(issues: securityReport.issues));
    return;
  }

  // ---------- Firebase ----------
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, stack) {
    debugPrint('⚠️ Firebase.initializeApp failed: $e\n$stack');
  }
  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (e, stack) {
    debugPrint('⚠️ anonymous sign-in failed: $e\n$stack');
  }
  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider: kDebugMode
          ? AndroidProvider.debug
          : AndroidProvider.playIntegrity,
      appleProvider: kDebugMode
          ? AppleProvider.debug
          : AppleProvider.deviceCheck,
    );
  } catch (e, stack) {
    debugPrint('⚠️ AppCheck.activate failed: $e\n$stack');
  }

  // ---------- Services ----------
  try {
    await PremiumService.initialize();
  } catch (e, stack) {
    debugPrint('⚠️ PremiumService.initialize failed: $e\n$stack');
  }
  try {
    await NotificationService.initialize();
  } catch (e, stack) {
    debugPrint('⚠️ NotificationService.initialize failed: $e\n$stack');
  }
  try {
    await PeriodicAzkarService.start();
  } catch (e, stack) {
    debugPrint('⚠️ PeriodicAzkarService.start failed: $e\n$stack');
  }

  // ---------- AudioService ----------
  try {
    await AudioService.init(
      builder: () => QuranAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId:
            'com.apexsec.noor_al_haramain_global.channel.audio',
        androidNotificationChannelName: 'تشغيل القرآن الكريم',
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (e, stack) {
    debugPrint('⚠️ AudioService.init failed: $e\n$stack');
  }

  // ---------- Launch payload (full-screen notif) ----------
  String? initialPayload;
  try {
    initialPayload = await NotificationService.getLaunchPayload();
  } catch (e, stack) {
    debugPrint('⚠️ getLaunchPayload failed: $e\n$stack');
  }

  // ---------- Global ErrorWidget ----------
  ErrorWidget.builder = (details) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _buildDarkTheme(),
        home: Material(
          color: const Color(0xFF0B132B),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  const Text(
                    'حدث خطأ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    details.exceptionAsString(),
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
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
    if (widget.initialPayload != null &&
        widget.initialPayload!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handlePayload(widget.initialPayload!);
      });
    }
  }

  void _handlePayload(String payload) {
    try {
      final parts = payload.split('|');
      if (parts.length < 5) return;
      navigatorKey.currentState?.pushNamed('/adhan', arguments: {
        'prayerName': parts[1],
        'prayerTime': parts[2],
        'cityName': parts[3],
        'muezzinName': parts[4],
        'isIqamaOnly': parts[0] == 'إقامة',
      });
    } catch (e, stack) {
      debugPrint('⚠️ _handlePayload failed: $e\n$stack');
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkTheme = _buildDarkTheme();
    return ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: MaterialApp(
        title: 'نور الحرمين',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: darkTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar', 'SA'),
          Locale('en', 'US'),
        ],
        locale: const Locale('ar', 'SA'),
        routes: {
          '/adhan': (context) {
            final args = ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>?;
            return AdhanScreen(
              prayerName: args?['prayerName'] ?? 'الصلاة',
              prayerTime: args?['prayerTime'] ?? '--:--',
              cityName: args?['cityName'] ?? '',
              muezzinName: args?['muezzinName'] ?? '',
              isIqamaOnly: args?['isIqamaOnly'] == true,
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
      theme: _buildDarkTheme(),
      home: SecurityBlockScreen(issues: issues),
    );
  }
}
