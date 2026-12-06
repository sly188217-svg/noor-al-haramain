import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static const int _persistentId = 999999;
  static const String _adhanChannelId = 'adhan_channel_v16';
  static const String _iqamaChannelId = 'iqama_channel_v16';
  static const String _persistentChannelId = 'persistent_channel_v16';
  static const String _notifIcon = '@mipmap/launcher_icon';
  static const String _muezzinKey = 'selected_muezzin';

  static const List<Map<String, String>> muezzins = [
    {'name': 'الشيخ عبد الرحمن السديس', 'file': 'adhan_sudais'},
    {'name': 'الشيخ ماهر المعيقلي', 'file': 'adhan_almuaiqly'},
    {'name': 'الشيخ ياسر الدوسري', 'file': 'adhan_yasser'},
    {'name': 'الشيخ ناصر القطامي', 'file': 'adhan_qassas'},
    {'name': 'الشيخ محمد مروان القصاص', 'file': 'adhan_qatami'},
    {'name': 'الشيخ سعد الغامدي', 'file': 'adhan_ghamdi'},
    {'name': 'الشيخ مشاري العفاسي', 'file': 'adhan_alafasy'},
    {'name': 'الشيخ عبد الباسط عبد الصمد', 'file': 'adhan_abdalbaset'},
    {'name': 'الشيخ محمد صديق المنشاوي', 'file': 'adhan_abdalbaset'},
    {'name': 'الشيخ محمود خليل الحصري', 'file': 'adhan_masr'},
    {'name': 'الشيخ مصطفى إسماعيل', 'file': 'adhan_makkah'},
    {'name': 'الشيخ عبد العزيز الزهراني', 'file': 'adhan_ghamdi'},
    {'name': 'الشيخ فارس عباد', 'file': 'adhan_madina'},
    {'name': 'الشيخ أحمد بن علي العجمي', 'file': 'adhan_alafasy'},
    {'name': 'الشيخ خالد الجليل', 'file': 'adhan_alaqsa'},
    {'name': 'الشيخ عبدالمجيد السريحي', 'file': 'abdelmajeed_al_suraihi'},
    {'name': 'الشيخ حمد أحمد الدغريري', 'file': 'hamad_ahmed_al_dughairi'},
    {'name': 'الشيخ عبد الله باعفيف', 'file': 'abdullah_baafif'},
    {'name': 'الشيخ علي أحمد ملا', 'file': 'adhan_makkah'},
    {'name': 'الشيخ هاشم السقاف', 'file': 'adhan_hashem_saqqaf'},
    {'name': 'الشيخ رعد الكردي', 'file': 'adhan_raad_kurdi'},
    {'name': 'الشيخ مهدي بري', 'file': 'adhan_mahdi_bari'},
    {'name': 'الشيخ أحمد النفيس', 'file': 'adhan_ahmed_nafees'},
    {'name': 'الشيخ نايف صالح فيده', 'file': 'adhan_madina'},
  ];

  static Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(_notifIcon);
    const linuxSettings =
        LinuxInitializationSettings(defaultActionName: 'Open notification');
    const initSettings =
        InitializationSettings(android: androidSettings, linux: linuxSettings);
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onTap,
      onDidReceiveBackgroundNotificationResponse: _onTapBackground,
    );
    await _createChannels();
    await _requestPermissions();
    _initialized = true;
  }

  static Future<String?> getLaunchPayload() async {
    try {
      final details = await _notifications.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        return details!.notificationResponse?.payload;
      }
    } catch (e) {
      debugPrint('getLaunchPayload: $e');
    }
    return null;
  }

  static Future<void> _createChannels() async {
    if (!Platform.isAndroid) return;
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    await android.createNotificationChannel(const AndroidNotificationChannel(
        _adhanChannelId, 'الأذان',
        importance: Importance.max, playSound: true, enableVibration: true));
    await android.createNotificationChannel(const AndroidNotificationChannel(
        _iqamaChannelId, 'الإقامة',
        importance: Importance.max, playSound: true, enableVibration: true));
    await android.createNotificationChannel(const AndroidNotificationChannel(
        _persistentChannelId, 'الصلاة القادمة',
        importance: Importance.low, playSound: false));
  }

  static Future<void> _requestPermissions() async {
    if (!Platform.isAndroid) return;
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    try {
      await (android as dynamic)?.requestFullScreenIntentPermission();
    } catch (_) {}
  }

  static void _onTap(NotificationResponse response) {
    if (response.payload != null && response.payload!.isNotEmpty) {
      _handlePayload(response.payload!);
    }
  }

  @pragma('vm:entry-point')
  static void _onTapBackground(NotificationResponse response) {}

  static void _handlePayload(String payload) {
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
    } catch (e) {
      debugPrint('_handlePayload: $e');
    }
  }

  static Future<String> getSelectedMuezzin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_muezzinKey) ?? 'adhan_sudais';
  }

  static Future<void> setSelectedMuezzin(String file) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_muezzinKey, file);
  }

  static Future<void> schedulePrayerNotifications(
    Map<String, String> prayerTimes,
    String cityName,
    String muezzinName,
  ) async {
    if (!_initialized) await initialize();
    try {
      final now = DateTime.now();
      for (final entry in prayerTimes.entries) {
        final prayerName = entry.key;
        final raw = entry.value.trim();
        if (raw.isEmpty) continue;

        final clean = raw.replaceAll(RegExp(r'\(.*\)'), '').trim();
        final parts = clean.split(':');
        if (parts.length < 2) continue;
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;

        var time = DateTime(now.year, now.month, now.day, hour, minute);
        if (time.isBefore(now)) {
          time = time.add(const Duration(days: 1));
        }

        final id = prayerName.hashCode & 0x7fffffff;
        final timeStr =
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

        await _notifications.zonedSchedule(
          id,
          'حان وقت $prayerName',
          'الله أكبر — حي على الصلاة',
          tz.TZDateTime.from(time, tz.local),
          NotificationDetails(
            android: AndroidNotificationDetails(
              _adhanChannelId,
              'الأذان',
              importance: Importance.max,
              priority: Priority.high,
              fullScreenIntent: true,
              category: AndroidNotificationCategory.alarm,
              playSound: true,
              sound: RawResourceAndroidNotificationSound(muezzinName),
              enableVibration: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'صلاة|$prayerName|$timeStr|$cityName|$muezzinName',
        );
      }
    } catch (e, stack) {
      debugPrint('schedulePrayerNotifications: $e\n$stack');
    }
  }

  static Future<void> showPersistentNotification({
    required String nextPrayer,
    required DateTime targetTime,
    required Duration remaining,
    required String hijriDate,
    required String city,
  }) async {
    if (!_initialized) await initialize();
    try {
      final title = nextPrayer.isNotEmpty
          ? 'الصلاة القادمة: $nextPrayer'
          : 'الصلاة القادمة';
      final timeStr =
          '${targetTime.hour.toString().padLeft(2, '0')}:${targetTime.minute.toString().padLeft(2, '0')}';
      final remainingStr = remaining.inMinutes > 0
          ? 'باقي ${remaining.inMinutes} دقيقة'
          : 'باقي أقل من دقيقة';
      final bodyLines = <String>[
        'الوقت: $timeStr',
        remainingStr,
        if (city.isNotEmpty) city,
        if (hijriDate.isNotEmpty) hijriDate,
      ];
      final body = bodyLines.join(' • ');
      await _notifications.show(
        _persistentId,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _persistentChannelId,
            'الصلاة القادمة',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            showWhen: false,
          ),
        ),
        payload: nextPrayer,
      );
    } catch (e, stack) {
      debugPrint('showPersistentNotification: $e\n$stack');
    }
  }

  static Future<void> cancelPersistentNotification() async {
    try {
      await _notifications.cancel(_persistentId);
    } catch (e) {
      debugPrint('cancelPersistentNotification: $e');
    }
  }

  static Future<bool> canUseFullScreenIntent() async {
    if (!Platform.isAndroid) return false;
    try {
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return false;
      try {
        final result =
            await (android as dynamic).canUseFullScreenIntent() as bool?;
        return result ?? false;
      } on NoSuchMethodError {
        return true;
      }
    } catch (e) {
      debugPrint('canUseFullScreenIntent: $e');
      return false;
    }
  }

  static Future<void> openFullScreenSettings() async {
    if (!Platform.isAndroid) return;
    try {
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      try {
        await (android as dynamic)?.requestFullScreenIntentPermission();
      } on NoSuchMethodError {}
    } catch (e) {
      debugPrint('openFullScreenSettings: $e');
    }
  }

  static Future<void> showTestNotification() async {
    if (!_initialized) await initialize();
    final muezzin = await getSelectedMuezzin();
    await _notifications.show(
      1001,
      'اختبار الأذان',
      'اضغط لفتح شاشة الأذان فوراً',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _adhanChannelId,
          'الأذان',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(muezzin),
          enableVibration: true,
        ),
      ),
      payload: 'صلاة|العصر|15:30|مكة المكرمة|$muezzin',
    );
  }

  static Future<void> showTestIqamaNotification() async {
    if (!_initialized) await initialize();
    final muezzin = await getSelectedMuezzin();
    await _notifications.show(
      1002,
      'اختبار الإقامة',
      'اضغط لفتح شاشة الإقامة فوراً',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _iqamaChannelId,
          'الإقامة',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(muezzin),
          enableVibration: true,
        ),
      ),
      payload: 'إقامة|العصر|15:45|مكة المكرمة|$muezzin',
    );
  }
}
