// lib/services/subscription_service.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// ═══════════════════════════════════════════════════════════
/// خدمة التحقق من الاشتراك — تعتمد على الخادم (Cloud Functions)
/// ولا تثق أبداً بمتغير محلي.
/// ═══════════════════════════════════════════════════════════
class SubscriptionService {
  static final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');

  static const String entitlementId = 'Noor Al-Haramain Premium';

  /// يستدعي Cloud Function للتحقق من الاشتراك على الخادم.
  /// ⚠️ لا تمنح الوصول عند الخطأ — ارجع false.
  static Future<bool> verifySubscription() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final callable = _functions.httpsCallable('verifySubscription');
      final result = await callable.call();
      final data = result.data as Map<String, dynamic>;
      final isActive = data['isActive'] == true;

      if (isActive) {
        // ✅ بعد التحقق، حدّث التوكن ليحتوي Custom Claim الجديد
        await user.getIdToken(true);
      }
      return isActive;
    } on FirebaseFunctionsException catch (e) {
      // ignore: avoid_print
      print('SubscriptionService error: ${e.code} — ${e.message}');
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('SubscriptionService unexpected error: $e');
      return false;
    }
  }

  /// قراءة سريعة من Firestore (بدون استدعاء RevenueCat في كل مرة).
  static Future<bool> getCachedStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    try {
      final callable = _functions.httpsCallable('getPremiumStatus');
      final result = await callable.call();
      final data = result.data as Map<String, dynamic>;
      return data['isActive'] == true;
    } catch (_) {
      return false;
    }
  }

  /// فحص إضافي: هل بيانات RevenueCat المحلية "موثوقة"؟
  /// (يعمل فقط عند تفعيل Trusted Entitlements)
  static Future<bool> isEntitlementTrusted() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final ent = info.entitlements.all[entitlementId];
      if (ent == null || !ent.isActive) return false;

      switch (ent.verificationResult) {
        case VerificationResult.verified:
        case VerificationResult.verifiedOnDevice:
          return true;
        case VerificationResult.notRequested:
          // لم يُطلب التحقق — اقبل مؤقتاً (سيُعاد التحقق من الخادم لاحقاً)
          return true;
        case VerificationResult.failed:
          return false;
      }
    } catch (_) {
      return false;
    }
  }
}
