import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/services/hijri_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/adhan_download_service.dart';
import '../../../core/widgets/sacred_luxury_ui.dart';
import '../../qibla/qibla_screen.dart';
import '../../kids/kids_stories_screen.dart';
import '../../adhan/adhan_screen.dart';

class IslamicBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = LuxuryPalette.goldPrimary.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.42;

    canvas.drawCircle(center, radius * 0.65, paint);
    canvas.drawCircle(center, radius, paint);

    for (int i = 0; i < 8; i++) {
      final angle = i * (pi / 4);
      final dx = radius * cos(angle);
      final dy = radius * sin(angle);
      final point = Offset(center.dx + dx, center.dy + dy);
      canvas.drawLine(center, point, paint);
      canvas.drawCircle(point, 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PrayerTab extends StatefulWidget {
  const PrayerTab({super.key});

  @override
  State<PrayerTab> createState() => _PrayerTabState();
}

class _PrayerTabState extends State<PrayerTab> with WidgetsBindingObserver {

  static const List<String> _dailyDuas = [
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
    'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ',
    'رَبِّ زِدْنِي عِلْمًا',
    'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
    'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ، وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    'اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
    'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا',
    'اللَّهُمَّ بَارِكْ لِي فِي دِينِي وَدُنْيَايَ وَآخِرَتِي',
    'اللَّهُمَّ اقْضِ عَنِّي الدَّيْنَ وَأَغْنِنِي مِنَ الْفَقْرِ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الصِّحَّةَ وَالْعَافِيَةَ وَالْأَمَانَةَ',
    'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
    'اللَّهُمَّ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    'اللَّهُمَّ أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ وَتَحَوُّلِ عَافِيَتِكَ',
    'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ حُبَّكَ وَحُبَّ مَنْ يُحِبُّكَ',
    'اللَّهُمَّ طَهِّرْ قَلْبِي مِنَ النِّفَاقِ وَعَمَلِي مِنَ الرِّيَاءِ',
    'اللَّهُمَّ اجْعَلْ خَيْرَ عُمُرِي آخِرَهُ وَخَيْرَ عَمَلِي خَاتِمَتَهُ',
    'اللَّهُمَّ أَرِنِي الْحَقَّ حَقًّا وَارْزُقْنِي اتِّبَاعَهُ',
    'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ',
    'اللَّهُمَّ يَسِّرْ لِي أَمْرِي وَاشْرَحْ لِي صَدْرِي',
    'اللَّهُمَّ لَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
    'اللَّهُمَّ انْفَعْنِي بِمَا عَلَّمْتَنِي وَعَلِّمْنِي مَا يَنْفَعُنِي',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ عَافِيَةً فِي الدُّنْيَا وَالْآخِرَةِ',
    'رَبِّ هَبْ لِي حُكْمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
    'اللَّهُمَّ أَعْطِنِي مِنْ خَيْرِ الدُّنْيَا وَالْآخِرَةِ',
    'اللَّهُمَّ أَعِنِّي عَلَى طَاعَتِكَ وَاجْعَلْنِي مِنْ عِبَادِكَ الصَّالِحِينَ',
  ];

  String get _todayDua {
    final day = DateTime.now().difference(DateTime(2024, 1, 1)).inDays;
    return _dailyDuas[day % _dailyDuas.length];
  }





  




  

  final ValueNotifier<Duration> _timeRemainingNotifier =
      ValueNotifier(Duration.zero);

  Map<String, dynamic> _prayerTimes = {};
  Map<String, dynamic> _weeklyPrayers = {};
  String _cityName = 'جاري التحميل...';
  String _nextPrayer = '--';
  bool _isLoading = true;
  bool _isDetectingLocation = false;
  String _errorMessage = '';
  String _userName = 'مستخدم';
  List<Map<String, dynamic>> _prayerList = [];

  double _userLat = 21.4225;
  double _userLng = 39.8262;

  String _selectedMuezzinId = 'adhan_sudais';
  String _selectedMuezzinName = 'الشيخ عبد الرحمن السديس';
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  Map<String, int> _prayerOffsets = {};
  Map<String, int> _iqamaOffsets = {};

  bool _showWeeklyTable = false;
  bool _showDua = false;

  Timer? _timer;
  Timer? _iqamaTimer;
  String? _lastAdhanTriggeredPrayer;
  DateTime _lastFetchTime = DateTime.now().subtract(const Duration(hours: 1));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserData();
    _loadMuezzinPreference();
    _loadPrayerOffsets();
    _loadLocationAndFetchTimes();
    _startCountdownTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePersistentNotification();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _iqamaTimer?.cancel();
    _audioPlayer.dispose();
    _timeRemainingNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (DateTime.now().difference(_lastFetchTime).inHours >= 1) {
        _loadLocationAndFetchTimes();
      }
      _updatePersistentNotification();
    }
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _userName = prefs.getString('user_name') ?? 'مستخدم');
    }
  }

  Future<void> _loadMuezzinPreference() async {
    final prefs = await SharedPreferences.getInstance();
    String id = prefs.getString('selected_muezzin') ?? 'adhan_sudais';
    final valid = NotificationService.muezzins.any((m) => m['file'] == id);
    if (!valid) {
      id = 'adhan_sudais';
      await prefs.setString('selected_muezzin', id);
    }
    final matching = NotificationService.muezzins.firstWhere(
      (m) => m['file'] == id,
      orElse: () => NotificationService.muezzins.first,
    );
    if (mounted) {
      setState(() {
        _selectedMuezzinId = id;
        _selectedMuezzinName = matching['name'] ?? 'مؤذن';
      });
    }
  }

  Future<void> _loadPrayerOffsets() async {
    final prefs = await SharedPreferences.getInstance();
    final savedOffsets = prefs.getString('prayer_offsets');
    final savedIqama = prefs.getString('iqama_offsets');
    if (savedOffsets != null) {
      try {
        _prayerOffsets = Map<String, int>.from(jsonDecode(savedOffsets));
      } catch (e) {
        _prayerOffsets = {};
      }
    }
    if (savedIqama != null) {
      try {
        _iqamaOffsets = Map<String, int>.from(jsonDecode(savedIqama));
      } catch (e) {
        _iqamaOffsets = {};
      }
    }
  }

  Future<void> _detectLocationAutomatically() async {
    if (_isDetectingLocation) return;
    setState(() => _isDetectingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack('📍 خدمة الموقع مغلقة. جاري فتح الإعدادات...');
        await Geolocator.openLocationSettings();
        await Future.delayed(const Duration(seconds: 3));
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          _showSnack('⚠️ لم يتم تفعيل خدمة الموقع. حاول مرة أخرى.');
          if (mounted) setState(() => _isDetectingLocation = false);
          return;
        }
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _showSnack('⚠️ الإذن مرفوض نهائياً. جاري فتح الإعدادات...');
        await Geolocator.openAppSettings();
        if (mounted) setState(() => _isDetectingLocation = false);
        return;
      }
      if (permission == LocationPermission.denied) {
        _showSnack('⚠️ لم يتم منح إذن الموقع.');
        if (mounted) setState(() => _isDetectingLocation = false);
        return;
      }
      _showSnack('📍 جاري تحديد موقعك...');
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );
      String city = 'موقعك';
      try {
        final placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          city = p.locality ??
              p.subAdministrativeArea ??
              p.administrativeArea ??
              p.country ??
              'موقعك';
        }
      } catch (e) {
        debugPrint("⚠️ $e");
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_lat', position.latitude);
      await prefs.setDouble('user_lng', position.longitude);
      await prefs.setString('user_city', city);
      await prefs.setBool('location_enabled', true);
      if (!mounted) return;
      setState(() {
        _userLat = position.latitude;
        _userLng = position.longitude;
        _cityName = city;
        _lastFetchTime = DateTime.now().subtract(const Duration(hours: 2));
      });
      await _loadLocationAndFetchTimes();
      _showSnack('✅ تم تحديد الموقع: $city');
    } on TimeoutException {
      _showSnack('⚠️ انتهت مهلة تحديد الموقع.');
    } catch (e) {
      _showSnack('⚠️ فشل تحديد الموقع. تأكد من تفعيل GPS.');
    } finally {
      if (mounted) setState(() => _isDetectingLocation = false);
    }
  }

  Future<void> _loadLocationAndFetchTimes() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedTimes = prefs.getString('cached_prayer_times');
    final cachedCity = prefs.getString('cached_city');
    if (cachedTimes != null && cachedCity != null) {
      try {
        _prayerTimes = Map<String, dynamic>.from(jsonDecode(cachedTimes));
        _cityName = cachedCity;
        _buildPrayerListFromTimes();
        if (mounted) setState(() => _isLoading = false);
      } catch (e) {
        debugPrint("⚠️ $e");
      }
    }
    if (DateTime.now().difference(_lastFetchTime).inHours >= 1) {
      if (mounted) setState(() => _isLoading = true);
      try {
        _userLat = prefs.getDouble('user_lat') ?? 21.4225;
        _userLng = prefs.getDouble('user_lng') ?? 39.8262;
        _cityName = prefs.getString('user_city') ?? 'مكة المكرمة';
        await _fetchPrayerTimesFromAPI();
        await _fetchWeeklyPrayers();
        await prefs.setString('cached_prayer_times', jsonEncode(_prayerTimes));
        await prefs.setString('cached_city', _cityName);
        _lastFetchTime = DateTime.now();
      } catch (e) {
        if (mounted) {
          setState(() =>
              _errorMessage = 'تعذر تحديث الأوقات، استخدم البيانات المخزنة');
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }


  Future<bool> _hasInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (_) {
      return false;
    }
  }

  Future<void> _fetchPrayerTimesFromAPI() async {
    // ✅ التحقق من الاتصال بالإنترنت أولاً
    if (!await _hasInternetConnection()) {
      debugPrint('⚠️ لا يوجد اتصال بالإنترنت - استخدام البيانات المخزنة');
      return;
    }
    final now = DateTime.now();
    final dateStr = DateFormat('dd-MM-yyyy').format(now);
    final url =
        'https://api.aladhan.com/v1/timings/$dateStr?latitude=$_userLat&longitude=$_userLng&method=4';
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['code'] == 200) {
          final timings = data['data']['timings'];
          _prayerTimes = {
            'Fajr':
                _applyOffset('Fajr', timings['Fajr']?.toString() ?? '00:00'),
            'Sunrise': _applyOffset(
                'Sunrise', timings['Sunrise']?.toString() ?? '00:00'),
            'Dhuhr':
                _applyOffset('Dhuhr', timings['Dhuhr']?.toString() ?? '00:00'),
            'Asr': _applyOffset('Asr', timings['Asr']?.toString() ?? '00:00'),
            'Maghrib': _applyOffset(
                'Maghrib', timings['Maghrib']?.toString() ?? '00:00'),
            'Isha':
                _applyOffset('Isha', timings['Isha']?.toString() ?? '00:00'),
          };
          _buildPrayerListFromTimes();
          await NotificationService.schedulePrayerNotifications(
            _prayerTimes.map((k, v) => MapEntry(k, v.toString())),
            _cityName,
            _selectedMuezzinName,
          );
          await _updatePersistentNotification();
        }
      }
    } catch (e) {
      debugPrint("⚠️ $e");
    }
  }

  String _applyOffset(String prayerName, String timeStr) {
    final offset = _prayerOffsets[prayerName] ?? 0;
    if (offset == 0) return timeStr;
    try {
      String clean = timeStr.replaceAll(RegExp(r'\(.*\)'), '').trim();
      clean =
          clean.replaceAll(RegExp(r'AM|PM', caseSensitive: false), '').trim();
      final parts = clean.split(':');
      if (parts.length != 2) return timeStr;
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      minute += offset;
      while (minute >= 60) {
        minute -= 60;
        hour++;
      }
      while (minute < 0) {
        minute += 60;
        hour--;
      }
      hour = hour.clamp(0, 23);
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timeStr;
    }
  }

  Future<void> _fetchWeeklyPrayers() async {
    if (_weeklyPrayers.isNotEmpty) return;
    final now = DateTime.now();
    Map<String, dynamic> weekly = {};
    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      final dateStr = DateFormat('dd-MM-yyyy').format(date);
      final url =
          'https://api.aladhan.com/v1/timings/$dateStr?latitude=$_userLat&longitude=$_userLng&method=4';
      try {
        final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['code'] == 200) {
            final timings = data['data']['timings'];
            weekly[DateFormat('EEEE', 'ar').format(date)] = {
              'Fajr':
                  _applyOffset('Fajr', timings['Fajr']?.toString() ?? '00:00'),
              'Dhuhr': _applyOffset(
                  'Dhuhr', timings['Dhuhr']?.toString() ?? '00:00'),
              'Asr': _applyOffset('Asr', timings['Asr']?.toString() ?? '00:00'),
              'Maghrib': _applyOffset(
                  'Maghrib', timings['Maghrib']?.toString() ?? '00:00'),
              'Isha':
                  _applyOffset('Isha', timings['Isha']?.toString() ?? '00:00'),
            };
          }
        }
      } catch (e) {
        debugPrint("⚠️ $e");
      }
    }
    if (mounted) setState(() => _weeklyPrayers = weekly);
  }

  void _buildPrayerListFromTimes() {
    final now = DateTime.now();
    final timeFormat = DateFormat('HH:mm');
    final nowStr = timeFormat.format(now);

    List<Map<String, dynamic>> prayers = [
      {
        'name': 'الفجر',
        'icon': Icons.wb_twilight_rounded,
        'time': _prayerTimes['Fajr']?.toString() ?? '00:00'
      },
      {
        'name': 'الشروق',
        'icon': Icons.wb_sunny_rounded,
        'time': _prayerTimes['Sunrise']?.toString() ?? '00:00'
      },
      {
        'name': 'الظهر',
        'icon': Icons.light_mode_rounded,
        'time': _prayerTimes['Dhuhr']?.toString() ?? '00:00'
      },
      {
        'name': 'العصر',
        'icon': Icons.wb_sunny_outlined,
        'time': _prayerTimes['Asr']?.toString() ?? '00:00'
      },
      {
        'name': 'المغرب',
        'icon': Icons.nights_stay_rounded,
        'time': _prayerTimes['Maghrib']?.toString() ?? '00:00'
      },
      {
        'name': 'العشاء',
        'icon': Icons.nightlight_round,
        'time': _prayerTimes['Isha']?.toString() ?? '00:00'
      },
    ];

    String nextName = 'العشاء';
    Duration remaining = Duration.zero;
    bool foundNext = false;

    for (var prayer in prayers) {
      final prayerTimeStr = (prayer['time'] ?? '00:00').toString();
      String cleanTime = prayerTimeStr.replaceAll(RegExp(r'\(.*\)'), '').trim();
      cleanTime = cleanTime
          .replaceAll(RegExp(r'AM|PM', caseSensitive: false), '')
          .trim();
      try {
        final prayerTime = DateFormat('HH:mm').parse(cleanTime);
        final nowTime = DateFormat('HH:mm').parse(nowStr);
        if (prayerTime.isAfter(nowTime) && !foundNext) {
          nextName = prayer['name']!;
          remaining = prayerTime.difference(nowTime);
          foundNext = true;
          prayer['isNext'] = true;
        } else {
          prayer['isNext'] = false;
        }
      } catch (e) {
        prayer['isNext'] = false;
      }
    }

    if (!foundNext) {
      nextName = 'الفجر (غداً)';
      try {
        final fajrRaw = (_prayerTimes['Fajr'] ?? '00:00').toString();
        final fajrStr = fajrRaw.replaceAll(RegExp(r'\(.*\)'), '').trim();
        final cleanFajr = fajrStr
            .replaceAll(RegExp(r'AM|PM', caseSensitive: false), '')
            .trim();
        final fajrTime = DateFormat('HH:mm').parse(cleanFajr);
        final nowTime = DateFormat('HH:mm').parse(nowStr);
        final secondsToMidnight =
            (24 * 3600) - (nowTime.hour * 3600 + nowTime.minute * 60);
        final fajrSeconds = fajrTime.hour * 3600 + fajrTime.minute * 60;
        remaining = Duration(seconds: secondsToMidnight + fajrSeconds);
      } catch (e) {
        remaining = const Duration(hours: 8);
      }
      prayers.first['isNext'] = true;
    }

    if (mounted) {
      setState(() {
        _prayerList = prayers;
        _nextPrayer = nextName;
        _timeRemainingNotifier.value = remaining;
      });
    }
  }

  void _startCountdownTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemainingNotifier.value > Duration.zero) {
        _timeRemainingNotifier.value -= const Duration(seconds: 1);
      } else {
        _loadLocationAndFetchTimes();
      }
      _checkAdhanTime();
      _updatePersistentNotification();
    });
  }

  Future<void> _updatePersistentNotification() async {
    try {
      if (!mounted || _prayerList.isEmpty) return;
      final hijri = HijriService.getHijriDate(DateTime.now());
      final nextPrayerTime = _calculateNextPrayerTime();
      if (nextPrayerTime == null) return;
      await NotificationService.showPersistentNotification(
        nextPrayer: _nextPrayer,
        targetTime: nextPrayerTime,
        remaining: _timeRemainingNotifier.value,
        hijriDate: hijri,
        city: _cityName,
      );
    } catch (e) {
      debugPrint("⚠️ $e");
    }
  }

  DateTime? _calculateNextPrayerTime() {
    try {
      final now = DateTime.now();
      for (var prayer in _prayerList) {
        final timeStr = (prayer['time'] ?? '').toString();
        final cleanTime = timeStr
            .replaceAll(RegExp(r'\(.*\)'), '')
            .replaceAll(RegExp(r'AM|PM', caseSensitive: false), '')
            .trim();
        if (cleanTime.isEmpty) continue;
        final parts = cleanTime.split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) continue;
        final prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
        if (prayerTime.isAfter(now)) return prayerTime;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void _checkAdhanTime() {
    if (!mounted) return;
    final now = DateTime.now();
    final currentTime = DateFormat('HH:mm').format(now);
    for (var prayer in _prayerList) {
      final name = prayer['name'] as String;
      final time = (prayer['time'] ?? '').toString();
      final cleanTime = time
          .replaceAll(RegExp(r'\(.*\)'), '')
          .replaceAll(RegExp(r'AM|PM', caseSensitive: false), '')
          .trim();
      if (cleanTime == currentTime &&
          _lastAdhanTriggeredPrayer != '$name-$currentTime') {
        if (name.contains('الشروق')) continue;
        _lastAdhanTriggeredPrayer = '$name-$currentTime';
        _triggerAdhanAutomatically(name);
        break;
      }
    }
  }

  Future<bool> _playAdhanFromAssets(String muezzinId) async {
    final assetSourcePath =
        await AdhanDownloadService.getAssetSourcePath(muezzinId);
    if (assetSourcePath == null) return false;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play(AssetSource(assetSourcePath));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _triggerAdhanAutomatically(String prayerName) async {
    if (mounted) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => AdhanScreen(
          prayerName: prayerName,
          prayerTime: _prayerTimes[prayerName]?.toString() ?? '--:--',
          cityName: _cityName,
          muezzinName: _selectedMuezzinId,
          isIqamaOnly: false,
        ),
      ));
    }

    try {
      await Future.delayed(const Duration(seconds: 5));
      await _playDuaAfterAdhan();
      _scheduleIqama(prayerName);
    } catch (e) {
      debugPrint('⚠️ Error in triggerAdhan: $e');
    }
  }

  void _scheduleIqama(String prayerName) {
    _iqamaTimer?.cancel();
    final iqamaDelay = _iqamaOffsets[prayerName] ?? 15;
    _showSnack('🕌 سيتم رفع الإقامة بعد $iqamaDelay دقيقة');
    _iqamaTimer = Timer(Duration(minutes: iqamaDelay), () {
      _showSnack('🕌 حان وقت الإقامة لصلاة $prayerName');
      if (mounted) {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => AdhanScreen(
            prayerName: prayerName,
            prayerTime: '',
            cityName: _cityName,
            muezzinName: _selectedMuezzinId,
            isIqamaOnly: true,
          ),
        ));
      }
    });
  }

  Future<void> _playDuaAfterAdhan() async {
    final AudioPlayer duaPlayer = AudioPlayer();
    try {
      await duaPlayer.setVolume(1.0);
      await duaPlayer.play(AssetSource('adhan/dua/dua_after_adhan.mp3'));
      await duaPlayer.onPlayerComplete.first;
      await duaPlayer.dispose();
    } catch (e) {
      try {
        await duaPlayer.dispose();
      } catch (_) {
        debugPrint("⚠️ ignored");
      }
    }
  }

  Future<void> _playAdhan(String prayerName) async {
    try {
      final started = await _playAdhanFromAssets(_selectedMuezzinId);
      if (!started) {
        _showSnack('⚠️ الأذان غير متاح');
        return;
      }
      if (mounted) setState(() => _isPlaying = true);
      _showSnack('🔊 تشغيل الأذان لصلاة $prayerName');
      try {
        await _audioPlayer.onPlayerComplete.first
            .timeout(const Duration(minutes: 10));
      } catch (_) {
        debugPrint("⚠️ ignored");
      }
      if (mounted) setState(() => _isPlaying = false);
      await Future.delayed(const Duration(milliseconds: 500));
      await _playDuaAfterAdhan();

      if (mounted) {
        setState(() => _showDua = true);
        await Future.delayed(const Duration(seconds: 5));
        if (mounted) setState(() => _showDua = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    if (mounted) setState(() => _isPlaying = false);
  }

  Future<void> _openDonation() async {
    const url = 'https://ehsan.sa/';
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnack('⚠️ تعذر فتح منصة إحسان');
      }
    } catch (e) {
      _showSnack('⚠️ خطأ: $e');
    }
  }

  void _openKidsStories() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const KidsStoriesScreen()));
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: LuxuryPalette.midnightBottom,
        content:
            Text(msg, style: const TextStyle(color: LuxuryPalette.textPrimary)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours.remainder(24));
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  void _showPrayerSettings(String prayerName) {
    if (prayerName.isEmpty) return;
    final currentOffset = _prayerOffsets[prayerName] ?? 0;
    final currentIqama = _iqamaOffsets[prayerName] ?? 15;
    int tempOffset = currentOffset;
    int tempIqama = currentIqama;
    String tempMuezzinId = _selectedMuezzinId;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0E192E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
                color: LuxuryPalette.goldPrimary.withValues(alpha: 0.45)),
          ),
          title: Text(
            '⚙️ إعدادات صلاة $prayerName',
            style: const TextStyle(
              color: LuxuryPalette.goldSoft,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              final validValue = NotificationService.muezzins
                      .any((m) => m['file'] == tempMuezzinId)
                  ? tempMuezzinId
                  : 'adhan_sudais';

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '🎙️ تغيير صوت الأذان:',
                    style: TextStyle(
                        color: LuxuryPalette.textMuted, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: LuxuryPalette.midnightTop,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            LuxuryPalette.goldPrimary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: DropdownButton<String>(
                      value: validValue,
                      dropdownColor: const Color(0xFF0E192E),
                      style: const TextStyle(color: LuxuryPalette.textPrimary),
                      underline: const SizedBox(),
                      isExpanded: true,
                      items: () {
                        final seen = <String>{};
                        final list = <DropdownMenuItem<String>>[];
                        for (final m in NotificationService.muezzins) {
                          final v = m['file'] ?? '';
                          if (v.isEmpty || !seen.add(v)) continue;
                          list.add(DropdownMenuItem<String>(
                            value: v,
                            child: Text(m['name']!),
                          ));
                        }
                        return list;
                      }(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => tempMuezzinId = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '⏱️ تعديل وقت الأذان يدوياً:',
                    style: TextStyle(
                        color: LuxuryPalette.textMuted, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: LuxuryPalette.goldPrimary),
                        onPressed: () => setDialogState(() => tempOffset -= 1),
                      ),
                      Text(
                        '$tempOffset دقيقة',
                        style: const TextStyle(
                          color: LuxuryPalette.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: LuxuryPalette.goldPrimary),
                        onPressed: () => setDialogState(() => tempOffset += 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '🕌 وقت الإقامة بعد الأذان:',
                    style: TextStyle(
                        color: LuxuryPalette.textMuted, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: LuxuryPalette.goldSoft),
                        onPressed: () {
                          if (tempIqama > 0) {
                            setDialogState(() => tempIqama -= 5);
                          }
                        },
                      ),
                      Text(
                        '$tempIqama دقيقة',
                        style: const TextStyle(
                          color: LuxuryPalette.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: LuxuryPalette.goldSoft),
                        onPressed: () => setDialogState(() => tempIqama += 5),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'إلغاء',
                style: TextStyle(color: LuxuryPalette.textMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuxuryPalette.goldPrimary,
                foregroundColor: LuxuryPalette.midnightTop,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('selected_muezzin', tempMuezzinId);
                await NotificationService.setSelectedMuezzin(tempMuezzinId);

                if (tempOffset != 0) {
                  _prayerOffsets[prayerName] = tempOffset;
                } else {
                  _prayerOffsets.remove(prayerName);
                }
                _iqamaOffsets[prayerName] = tempIqama;

                await prefs.setString(
                    'prayer_offsets', jsonEncode(_prayerOffsets));
                await prefs.setString(
                    'iqama_offsets', jsonEncode(_iqamaOffsets));

                final matching = NotificationService.muezzins.firstWhere(
                  (m) => m['file'] == tempMuezzinId,
                  orElse: () => NotificationService.muezzins.first,
                );
                if (mounted) {
                  setState(() {
                    _selectedMuezzinId = tempMuezzinId;
                    _selectedMuezzinName = matching['name'] ?? 'مؤذن';
                  });
                }
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadLocationAndFetchTimes();
              },
              child: const Text(
                'تطبيق',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDuaScreen() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [LuxuryPalette.midnightTop, LuxuryPalette.midnightBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: LuxuryGlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mosque_rounded,
                    color: LuxuryPalette.goldPrimary, size: 54),
                const SizedBox(height: 14),
                const Text(
                  'دعاء الأذان',
                  style: TextStyle(
                    color: LuxuryPalette.goldSoft,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Amiri',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: LuxuryPalette.textPrimary,
                    fontSize: 19,
                    fontFamily: 'Amiri',
                    height: 1.85,
                  ),
                ),
                const SizedBox(height: 20),
                const CircularProgressIndicator(
                  color: LuxuryPalette.goldPrimary,
                  strokeWidth: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openQiblaScreen() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const QiblaScreen()));
  }

  Widget _buildQuickActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? LuxuryPalette.goldPrimary.withValues(alpha: 0.24)
              : const Color(0xFF0E192E).withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? LuxuryPalette.goldPrimary
                : LuxuryPalette.goldPrimary.withValues(alpha: 0.26),
            width: isActive ? 1.3 : 0.9,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color:
                  isActive ? LuxuryPalette.goldSoft : LuxuryPalette.goldPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? LuxuryPalette.goldSoft
                    : LuxuryPalette.textPrimary,
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().currentLang;
    if (_showDua) return _buildDuaScreen();

    final now = DateTime.now();
    String gregorianDate;
    try {
      gregorianDate = DateFormat('dd MMMM yyyy', lang).format(now);
    } catch (e) {
      gregorianDate = DateFormat('dd MMMM yyyy', 'ar').format(now);
    }
    String hijriDate = '';
    try {
      hijriDate = HijriService.getHijriDate(now);
    } catch (e) {
      hijriDate = '';
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [LuxuryPalette.midnightTop, LuxuryPalette.midnightBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: IslamicBackgroundPainter(),
            ),
          ),
          SafeArea(
            top: false,
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: LuxuryPalette.goldPrimary,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_rounded,
                                        color: LuxuryPalette.goldPrimary,
                                        size: 17,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          _cityName,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: LuxuryPalette.textPrimary,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Amiri',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '👤 $_userName',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: LuxuryPalette.textMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  gregorianDate,
                                  style: const TextStyle(
                                    color: LuxuryPalette.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                                if (hijriDate.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    hijriDate,
                                    style: const TextStyle(
                                      color: LuxuryPalette.goldSoft,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LuxuryGlassCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.record_voice_over_rounded,
                                color: LuxuryPalette.goldPrimary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'المؤذن: $_selectedMuezzinName',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: LuxuryPalette.textPrimary,
                                    fontSize: 12.5,
                                    fontFamily: 'Amiri',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  _todayDua,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: LuxuryPalette.goldSoft.withValues(alpha: 0.8),
                                    fontSize: 11,
                                    fontFamily: 'Amiri',
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildQuickActionChip(
                                icon: Icons.calendar_view_week_rounded,
                                label: '7 أيام',
                                onTap: () {
                                  setState(() =>
                                      _showWeeklyTable = !_showWeeklyTable);
                                  if (_showWeeklyTable) _fetchWeeklyPrayers();
                                },
                                isActive: _showWeeklyTable,
                              ),
                              const SizedBox(width: 8),
                              _buildQuickActionChip(
                                icon: Icons.explore_rounded,
                                label: 'القبلة',
                                onTap: _openQiblaScreen,
                              ),
                              const SizedBox(width: 8),
                              _buildQuickActionChip(
                                icon: Icons.auto_stories_rounded,
                                label: 'قصص أطفال',
                                onTap: _openKidsStories,
                              ),
                              const SizedBox(width: 8),
                              _buildQuickActionChip(
                                icon: Icons.volunteer_activism_rounded,
                                label: 'تبرع',
                                onTap: _openDonation,
                              ),
                              const SizedBox(width: 8),
                              _buildQuickActionChip(
                                icon: Icons.my_location_rounded,
                                label:
                                    _isDetectingLocation ? 'جاري...' : 'موقعي',
                                onTap: _detectLocationAutomatically,
                                isActive: _isDetectingLocation,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_showWeeklyTable && _weeklyPrayers.isNotEmpty) ...[
                          LuxuryGlassCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '📅 الأيام السبعة القادمة',
                                  style: TextStyle(
                                    color: LuxuryPalette.goldSoft,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ..._weeklyPrayers.entries.map((entry) {
                                  final day = entry.key;
                                  final times =
                                      entry.value as Map<String, dynamic>;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 3),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          day,
                                          style: const TextStyle(
                                            color: LuxuryPalette.textPrimary,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: [
                                              _buildMiniTime(
                                                  'فجر',
                                                  times['Fajr']?.toString() ??
                                                      '--'),
                                              _buildMiniTime(
                                                  'ظهر',
                                                  times['Dhuhr']?.toString() ??
                                                      '--'),
                                              _buildMiniTime(
                                                  'عصر',
                                                  times['Asr']?.toString() ??
                                                      '--'),
                                              _buildMiniTime(
                                                  'مغرب',
                                                  times['Maghrib']
                                                          ?.toString() ??
                                                      '--'),
                                              _buildMiniTime(
                                                  'عشاء',
                                                  times['Isha']?.toString() ??
                                                      '--'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        LuxuryGlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'الصلاة القادمة',
                                        style: TextStyle(
                                          color: LuxuryPalette.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _nextPrayer,
                                        style: const TextStyle(
                                          color: LuxuryPalette.goldSoft,
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Amiri',
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: _isPlaying
                                        ? _stopAudio
                                        : () => _playAdhan(_nextPrayer),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            LuxuryPalette.goldSoft,
                                            LuxuryPalette.goldPrimary,
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: LuxuryPalette.goldPrimary
                                                .withValues(alpha: 0.35),
                                            blurRadius: 12,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        _isPlaying
                                            ? Icons.stop_rounded
                                            : Icons.play_arrow_rounded,
                                        color: LuxuryPalette.midnightTop,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'الوقت المتبقي',
                                    style: TextStyle(
                                      color: LuxuryPalette.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  ValueListenableBuilder(
                                    valueListenable: _timeRemainingNotifier,
                                    builder: (context, value, child) {
                                      return Text(
                                        _formatDuration(value),
                                        style: const TextStyle(
                                          color: LuxuryPalette.textPrimary,
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.8,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: (1 -
                                        (_timeRemainingNotifier
                                                .value.inSeconds /
                                            86400))
                                    .clamp(0.0, 1.0),
                                backgroundColor: Colors.white12,
                                color: LuxuryPalette.goldPrimary,
                                minHeight: 4,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _prayerList.length,
                            itemBuilder: (context, index) {
                              final prayer = _prayerList[index];
                              final isNext = prayer['isNext'] ?? false;
                              final prayerName =
                                  prayer['name']?.toString() ?? '';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 7),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isNext
                                      ? LuxuryPalette.goldPrimary
                                          .withValues(alpha: 0.16)
                                      : const Color(0xFF0E192E)
                                          .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isNext
                                        ? LuxuryPalette.goldPrimary
                                        : LuxuryPalette.goldPrimary
                                            .withValues(alpha: 0.2),
                                    width: isNext ? 1.4 : 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          prayer['icon'] as IconData? ??
                                              Icons.access_time_rounded,
                                          color: isNext
                                              ? LuxuryPalette.goldSoft
                                              : LuxuryPalette.textMuted,
                                          size: 21,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          prayerName,
                                          style: TextStyle(
                                            color: isNext
                                                ? LuxuryPalette.goldSoft
                                                : LuxuryPalette.textPrimary,
                                            fontSize: 15.5,
                                            fontFamily: 'Amiri',
                                            fontWeight: isNext
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.settings_rounded,
                                            color: LuxuryPalette.goldPrimary,
                                            size: 17,
                                          ),
                                          onPressed: () =>
                                              _showPrayerSettings(prayerName),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.volume_up_rounded,
                                            color: LuxuryPalette.goldPrimary,
                                            size: 17,
                                          ),
                                          onPressed: () =>
                                              _playAdhan(prayerName),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          prayer['time']?.toString() ?? '--:--',
                                          style: TextStyle(
                                            color: isNext
                                                ? LuxuryPalette.goldSoft
                                                : LuxuryPalette.textPrimary,
                                            fontSize: 15,
                                            fontWeight: isNext
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: LuxuryPalette.goldSoft,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTime(String name, String time) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: LuxuryPalette.midnightTop.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: LuxuryPalette.goldPrimary.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        '$name: $time',
        style: const TextStyle(
          color: LuxuryPalette.textMuted,
          fontSize: 9,
        ),
      ),
    );
  }
}
