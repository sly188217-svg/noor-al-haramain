import 'package:shared_preferences/shared_preferences.dart';

class DailyUsageService {
  /// التحقق من عدد الاستخدامات المتبقية اليوم
  static Future<int> getRemainingUses(String featureKey) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastDate = prefs.getString('last_date_$featureKey') ?? '';
    int used = prefs.getInt('used_$featureKey') ?? 0;

    // إذا تغير اليوم، نصفّر العداد
    if (lastDate != today) {
      await prefs.setString('last_date_$featureKey', today);
      await prefs.setInt('used_$featureKey', 0);
      used = 0;
    }
    return 2 - used; // الحد الأقصى هو استخدامان في اليوم
  }

  /// استهلاك استخدام واحد (ترجع false إذا انتهى الحد)
  static Future<bool> consumeUse(String featureKey) async {
    final remaining = await getRemainingUses(featureKey);
    if (remaining <= 0) return false;

    final prefs = await SharedPreferences.getInstance();
    final used = prefs.getInt('used_$featureKey') ?? 0;
    await prefs.setInt('used_$featureKey', used + 1);
    return true;
  }
}
