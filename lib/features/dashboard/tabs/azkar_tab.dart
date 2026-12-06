import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/widgets/sacred_luxury_ui.dart';

class AzkarTab extends StatefulWidget {
  const AzkarTab({super.key});
  @override
  State<AzkarTab> createState() => _AzkarTabState();
}

class _AzkarTabState extends State<AzkarTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FlutterTts _flutterTts = FlutterTts();

  // ═══════════════════════════════════════════════════════════
  // 🌅 أذكار الصباح (قائمة ضخمة)
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _morningAzkar = [
    {'text': 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ. اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ... (آية الكرسي)', 'count': 1},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ هُوَ اللَّهُ أَحَدٌ... (سورة الإخلاص)', 'count': 3},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ... (سورة الفلق)', 'count': 3},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ أَعُوذُ بِرَبِّ النَّاسِ... (سورة الناس)', 'count': 3},
    {'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ فَتْحَهُ وَنَصْرَهُ وَنُورَهُ وَبَرَكَتَهُ وَهُدَاهُ.', 'count': 1},
    {'text': 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ.', 'count': 1},
    {'text': 'سَيِّدُ الِاسْتِغْفَارِ: اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.', 'count': 1},
    {'text': 'أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ.', 'count': 1},
    {'text': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.', 'count': 3},
    {'text': 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ، وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.', 'count': 7},
    {'text': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'count': 3},
    {'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا.', 'count': 3},
    {'text': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي.', 'count': 1},
    {'text': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'count': 3},
    {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 'count': 100},
    {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', 'count': 10},
    {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ.', 'count': 100},
    {'text': 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.', 'count': 10},
  ];

  // ═══════════════════════════════════════════════════════════
  // 🌙 أذكار المساء
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _eveningAzkar = [
    {'text': 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ. اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ... (آية الكرسي)', 'count': 1},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ هُوَ اللَّهُ أَحَدٌ... (سورة الإخلاص)', 'count': 3},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ... (سورة الفلق)', 'count': 3},
    {'text': 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. قُلْ أَعُوذُ بِرَبِّ النَّاسِ... (سورة الناس)', 'count': 3},
    {'text': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ فَتْحَهَا وَنَصْرَهَا وَنُورَهَا وَبَرَكَتَهَا وَهُدَاهَا.', 'count': 1},
    {'text': 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ.', 'count': 1},
    {'text': 'سَيِّدُ الِاسْتِغْفَارِ: اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ...', 'count': 1},
    {'text': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'count': 3},
    {'text': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.', 'count': 3},
    {'text': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'count': 3},
    {'text': 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ، وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.', 'count': 7},
    {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 'count': 100},
    {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ...', 'count': 10},
    {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ.', 'count': 100},
  ];

  // ═══════════════════════════════════════════════════════════
  // 😴 أذكار النوم
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _sleepAzkar = [
    {'text': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', 'count': 1},
    {'text': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.', 'count': 3},
    {'text': 'بِاسْمِكَ رَبِّ وَضَعْتُ جَنْبِي وَبِكَ أَرْفَعُهُ، إِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا.', 'count': 1},
    {'text': 'سُبْحَانَ اللَّهِ.', 'count': 33},
    {'text': 'الْحَمْدُ لِلَّهِ.', 'count': 33},
    {'text': 'اللَّهُ أَكْبَرُ.', 'count': 34},
    {'text': 'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ، لَا مَلْجَأَ وَلَا مَنْجَا مِنْكَ إِلَّا إِلَيْكَ، آمَنْتُ بِكِتَابِكَ الَّذِي أَنْزَلْتَ، وَبِنَبِيِّكَ الَّذِي أَرْسَلْتَ.', 'count': 1},
    {'text': 'آيَةُ الْكُرْسِيِّ.', 'count': 1},
    {'text': 'سورة الإخلاص', 'count': 3},
    {'text': 'سورة الفلق', 'count': 3},
    {'text': 'سورة الناس', 'count': 3},
  ];

  // ═══════════════════════════════════════════════════════════
  // 🕌 أذكار بعد الصلاة
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _prayerAzkar = [
    {'text': 'أَسْتَغْفِرُ اللَّهَ (ثلاثاً)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.', 'count': 1},
    {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', 'count': 1},
    {'text': 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ.', 'count': 1},
    {'text': 'سُبْحَانَ اللَّهِ.', 'count': 33},
    {'text': 'الْحَمْدُ لِلَّهِ.', 'count': 33},
    {'text': 'اللَّهُ أَكْبَرُ.', 'count': 33},
    {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ...', 'count': 1},
    {'text': 'آيَةُ الْكُرْسِيِّ.', 'count': 1},
    {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا.', 'count': 1},
    {'text': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.', 'count': 1},
  ];

  // ═══════════════════════════════════════════════════════════
  // 🤲 أدعية قرآنية ونبوية (لا نهائية)
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _duas = [
    {'text': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ', 'count': 1},
    {'text': 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ', 'count': 1},
    {'text': 'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا', 'count': 1},
    {'text': 'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ', 'count': 1},
    {'text': 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي', 'count': 1},
    {'text': 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا', 'count': 1},
    {'text': 'رَبِّ زِدْنِي عِلْمًا', 'count': 1},
    {'text': 'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ', 'count': 1},
    {'text': 'رَبِّ هَبْ لِي حُكْمًا وَأَلْحِقْنِي بِالصَّالِحِينَ', 'count': 1},
    {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى', 'count': 1},
    {'text': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ', 'count': 1},
    {'text': 'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي', 'count': 1},
    {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا', 'count': 1},
  ];

  // ═══════════════════════════════════════════════════════════
  // 🕋 الرقية الشرعية
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _ruqyah = [
    {'text': 'بِسْمِ اللَّهِ أَرْقِيكَ مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنٍ حَاسِدٍ، اللَّهُ يَشْفِيكَ.', 'count': 3},
    {'text': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ، وَشَرِّ عِبَادِهِ.', 'count': 3},
    {'text': 'أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ.', 'count': 7},
    {'text': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ.', 'count': 3},
    {'text': 'اللَّهُمَّ رَبَّ النَّاسِ، أَذْهِبِ الْبَاسَ، اشْفِ أَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ.', 'count': 3},
    {'text': 'أَسْأَلُ اللَّهَ الْعَظِيمَ رَبَّ الْعَرْشِ الْعَظِيمِ أَنْ يَشْفِيَكَ.', 'count': 7},
  ];

  // ═══════════════════════════════════════════════════════════
  // 📺 البث المباشر
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, String>> _liveStreams = [
    {'name': 'الحرم المكي', 'nameEn': 'Makkah Live', 'icon': '🕋', 'url': 'https://www.youtube.com/@SaudiQuranTv/live'},
    {'name': 'المسجد النبوي', 'nameEn': 'Madinah Live', 'icon': '🕌', 'url': 'https://www.youtube.com/@SaudiSunnahTv/live'},
  ];

  // ═══════════════════════════════════════════════════════════
  // 📿 السبحة
  // ═══════════════════════════════════════════════════════════
  int _tasbihCount = 0;
  String _selectedDhikr = 'سبحان الله';
  Map<String, int> _tasbihCounts = {};

  final List<String> _dhikrList = [
    'سبحان الله', 'الحمد لله', 'لا إله إلا الله', 'الله أكبر', 'أستغفر الله',
    'لا حول ولا قوة إلا بالله', 'اللهم صل على محمد', 'سبحان الله وبحمده', 'لا إله إلا الله وحده لا شريك له',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _loadTasbihPreference();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("ar-SA");
    await _flutterTts.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _loadTasbihPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDhikr = prefs.getString('tasbih_dhikr');
    final savedCounts = prefs.getString('tasbih_counts');
    if (!mounted) return;
    Map<String, int> loadedCounts = {};
    if (savedCounts != null) {
      try {
        final decoded = jsonDecode(savedCounts) as Map<String, dynamic>;
        loadedCounts = decoded.map((key, value) => MapEntry(key, (value as num).toInt()));
      } catch (_) {}
    }
    setState(() {
      if (savedDhikr != null) _selectedDhikr = savedDhikr;
      _tasbihCounts = loadedCounts;
      _tasbihCount = _tasbihCounts[_selectedDhikr] ?? 0;
    });
  }

  Future<void> _saveTasbihPreference() async {
    final prefs = await SharedPreferences.getInstance();
    _tasbihCounts[_selectedDhikr] = _tasbihCount;
    await prefs.setString('tasbih_dhikr', _selectedDhikr);
    await prefs.setString('tasbih_counts', jsonEncode(_tasbihCounts));
  }

  void _incrementTasbih() {
    HapticFeedback.mediumImpact();
    _flutterTts.speak(_selectedDhikr);
    setState(() => _tasbihCount++);
    _saveTasbihPreference();
  }

  void _decrementTasbih() {
    if (_tasbihCount <= 0) return;
    HapticFeedback.lightImpact();
    setState(() => _tasbihCount--);
    _saveTasbihPreference();
  }

  Future<void> _resetCurrentTasbih() async {
    if (_tasbihCount == 0) return;
    setState(() => _tasbihCount = 0);
    _tasbihCounts[_selectedDhikr] = 0;
    _saveTasbihPreference();
  }

  Future<void> _openLiveStream(String url, String title) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('$e');
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ تم نسخ الذكر'), backgroundColor: Color(0xFF1C2541)),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🎨 بناء الواجهات الفاخرة
  // ═══════════════════════════════════════════════════════════
  Widget _buildAzkarList(List<Map<String, dynamic>> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final count = item['count'] ?? 1;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LuxuryGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item['text']!,
                  style: const TextStyle(color: Colors.white, fontSize: 19, fontFamily: 'Amiri', height: 1.9),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, color: LuxuryPalette.goldPrimary, size: 20),
                          onPressed: () => _copyToClipboard(item['text']!),
                          tooltip: 'نسخ',
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up, color: LuxuryPalette.goldPrimary, size: 24),
                          onPressed: () => _flutterTts.speak(item['text']!),
                          tooltip: 'استماع',
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        '🔄 $count مرات',
                        style: const TextStyle(color: LuxuryPalette.goldPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveStreams() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _liveStreams.length,
      itemBuilder: (context, index) {
        final stream = _liveStreams[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => _openLiveStream(stream['url']!, stream['name']!),
            child: LuxuryGlassCard(
              child: Row(
                children: [
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.5)),
                    ),
                    child: Center(child: Text(stream['icon']!, style: const TextStyle(fontSize: 30))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stream['name']!,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          children: [
                            Icon(Icons.circle, color: Colors.red, size: 8),
                            SizedBox(width: 4),
                            Text('بث مباشر الآن', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_circle_fill, color: LuxuryPalette.goldPrimary, size: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSmartTasbih() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          LuxuryGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String>(
              value: _selectedDhikr,
              dropdownColor: LuxuryPalette.midnightBottom,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              underline: const SizedBox(),
              isExpanded: true,
              items: _dhikrList.map((dhikr) {
                final count = _tasbihCounts[dhikr] ?? 0;
                return DropdownMenuItem(
                  value: dhikr,
                  child: Row(
                    children: [
                      Text(dhikr, style: const TextStyle(color: Colors.white, fontSize: 18, fontFamily: 'Amiri')),
                      const Spacer(),
                      if (count > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: LuxuryPalette.goldPrimary, borderRadius: BorderRadius.circular(10)),
                          child: Text('$count', style: const TextStyle(color: LuxuryPalette.midnightTop, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  _tasbihCounts[_selectedDhikr] = _tasbihCount;
                  setState(() { _selectedDhikr = value; _tasbihCount = _tasbihCounts[value] ?? 0; });
                  _saveTasbihPreference();
                }
              },
            ),
          ),
          const SizedBox(height: 40),
          
          // ✅ زر التسبيح الفاخر
          GestureDetector(
            onTap: _incrementTasbih,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LuxuryPalette.midnightTop,
                border: Border.all(color: LuxuryPalette.goldPrimary, width: 3),
                boxShadow: [
                  BoxShadow(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 10),
                  const BoxShadow(color: Colors.black45, blurRadius: 20, offset: Offset(-5, -5)),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_tasbihCount',
                      style: const TextStyle(color: LuxuryPalette.goldSoft, fontSize: 60, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 3))]),
                    ),
                    const SizedBox(height: 6),
                    const Text('اضغط للعد', style: TextStyle(color: LuxuryPalette.textMuted, fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGlassCircleButton(icon: Icons.remove, color: Colors.orange, onTap: _decrementTasbih),
              const SizedBox(width: 20),
              _buildGlassCircleButton(icon: Icons.refresh, color: LuxuryPalette.goldPrimary, onTap: _resetCurrentTasbih),
              const SizedBox(width: 20),
              _buildGlassCircleButton(icon: Icons.add, color: Colors.green, onTap: _incrementTasbih),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCircleButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64, height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SacredBackgroundScaffold(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              color: LuxuryPalette.midnightBottom.withValues(alpha: 0.8),
              border: Border(bottom: BorderSide(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.2))),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: LuxuryPalette.goldPrimary,
              indicatorWeight: 3,
              labelColor: LuxuryPalette.goldPrimary,
              unselectedLabelColor: LuxuryPalette.textMuted,
              isScrollable: true,
              tabs: const [
                Tab(text: '🌅 صباح'),
                Tab(text: '🌙 مساء'),
                Tab(text: '😴 نوم'),
                Tab(text: '🕌 صلاة'),
                Tab(text: '🤲 أدعية'),
                Tab(text: '🕋 رقية'),
                Tab(text: '📺 بث'),
                Tab(text: '📿 تسبيح'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAzkarList(_morningAzkar),
                _buildAzkarList(_eveningAzkar),
                _buildAzkarList(_sleepAzkar),
                _buildAzkarList(_prayerAzkar),
                _buildAzkarList(_duas),
                _buildAzkarList(_ruqyah),
                _buildLiveStreams(),
                _buildSmartTasbih(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
