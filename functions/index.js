// functions/index.js
const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

// المفتاح السري من RevenueCat (sk_...) يُخزَّن في متغيرات بيئة Firebase:
// firebase functions:secrets:set REVENUECAT_SECRET_KEY
const REVENUECAT_SECRET_KEY = process.env.REVENUECAT_SECRET_KEY;

// ⚠️ عدّل هذا الاسم ليطابق Entitlement ID في RevenueCat
const ENTITLEMENT_ID = "Noor Al-Haramain Premium";

/**
 * يتحقق من حالة الاشتراك عبر RevenueCat API (server-to-server)
 * ويحدّث Custom Claim على Firebase Auth.
 */
exports.verifySubscription = functions
    .runWith({secrets: ["REVENUECAT_SECRET_KEY"]})
    .https.onCall(async (data, context) => {
      // 1. المستخدم يجب أن يكون مسجلاً
      if (!context.auth) {
        throw new functions.https.HttpsError(
            "unauthenticated",
            "يجب تسجيل الدخول أولاً."
        );
      }

      if (!REVENUECAT_SECRET_KEY) {
        throw new functions.https.HttpsError(
            "failed-precondition",
            "Missing REVENUECAT_SECRET_KEY"
        );
      }

      const uid = context.auth.uid;

      // 2. استدعاء RevenueCat API
      let response;
      try {
        response = await fetch(
            `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(uid)}`,
            {
              method: "GET",
              headers: {
                "Accept": "application/json",
                "Authorization": `Bearer ${REVENUECAT_SECRET_KEY}`,
                "X-Platform": "android",
              },
            }
        );
      } catch (err) {
        console.error("RevenueCat fetch failed:", err);
        throw new functions.https.HttpsError(
            "unavailable",
            "تعذر الاتصال بخادم الاشتراكات."
        );
      }

      if (!response.ok) {
        console.error("RevenueCat error", response.status, await response.text());
        throw new functions.https.HttpsError(
            "internal",
            "فشل التحقق من الاشتراك."
        );
      }

      const payload = await response.json();
      const ent = (payload.subscriber &&
                   payload.subscriber.entitlements &&
                   payload.subscriber.entitlements[ENTITLEMENT_ID]) || null;

      // 3. تحديد إذا كان نشطاً
      let isActive = false;
      let expiresDate = null;
      if (ent) {
        expiresDate = ent.expires_date || null;
        if (!expiresDate) {
          isActive = true; // مدى الحياة
        } else {
          isActive = new Date(expiresDate) > new Date();
        }
      }

      // 4. تحديث Custom Claim (لقواعد Firestore/Storage)
      try {
        await admin.auth().setCustomUserClaims(uid, {premium: isActive});
      } catch (err) {
        console.error("setCustomUserClaims failed:", err);
      }

      // 5. (اختياري) تخزين في Firestore للرجوع السريع
      try {
        await admin.firestore()
            .collection("customers")
            .doc(uid)
            .set({
              premium: isActive,
              entitlementId: ENTITLEMENT_ID,
              expiresDate: expiresDate,
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            }, {merge: true});
      } catch (err) {
        console.error("Firestore write failed:", err);
      }

      return {
        isActive: isActive,
        expiresDate: expiresDate,
        entitlementId: ENTITLEMENT_ID,
      };
    });

/**
 * (اختياري) دالة مساعدة لقراءة الحالة من Firestore بدون استدعاء RevenueCat كل مرة.
 */
exports.getPremiumStatus = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "يجب تسجيل الدخول أولاً."
    );
  }
  const uid = context.auth.uid;
  const doc = await admin.firestore()
      .collection("customers")
      .doc(uid)
      .get();
  const d = doc.data() || {};
  return {
    isActive: d.premium === true,
    expiresDate: d.expiresDate || null,
  };
});
