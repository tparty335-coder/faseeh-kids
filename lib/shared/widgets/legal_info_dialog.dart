import 'package:flutter/material.dart';

/// Shared Arabic RTL dialog displaying Privacy Policy & Terms of Use.
/// Used by both Parent Dashboard and Paywall to keep legal disclosures consistent.
class LegalInfoDialog {
  LegalInfoDialog._();

  static const String privacyPolicyUrl =
      'https://tparty335-coder.github.io/faseeh-kids-privacy/';

  static const String accountDeletionUrl =
      'https://tparty335-coder.github.io/faseeh-kids-privacy/delete-account.html';

  static const String supportEmail = 'lingobanana0@gmail.com';

  static const String privacyText =
      'صُمِّم تطبيق «فصيح الصغار» وفق مبادئ حماية خصوصية الأطفال على الإنترنت (COPPA) '
      'وسياسات عائلات Google Play:\n\n'
      '١. بيانات التعلم (الاسم الرمزي للطفل، الفئة العمرية، التقدم والنجوم، الإعدادات) '
      'تُحفظ محلياً على الجهاز، ولا تُرفع سحابياً إلا إذا اختار ولي الأمر تسجيل الدخول اختيارياً '
      'عبر «الحساب السحابي لولي الأمر» خلف بوابة الآباء لحفظ نسخة احتياطية مشفّرة أثناء النقل '
      'باستخدام Firebase Authentication وCloud Firestore (بريد ولي الأمر فقط، ولا يُطلب بريد للطفل).\n'
      '٢. يستخدم التطبيق خدمة Firebase Crashlytics لرصد الأعطال التقنية، وخدمة Firebase Analytics '
      'بوضع حماية الأطفال (إحصاءات مجمّعة مجهولة بمعرّف تثبيت Firebase غير إعلاني، مع تعطيل معرّف '
      'الإعلانات AD_ID وأذونات ACCESS_ADSERVICES_* وSSAID والتخصيص الإعلاني وإيقاف التجميع التلقائي '
      'حتى ضبط الموافقة).\n'
      '٣. يستخدم التطبيق خدمة RevenueCat للتحقق من حالة الاشتراك وإدارة واستعادة '
      'المشتريات عبر Google Play باستخدام معرّف مستخدم مجهول وإيصالات الشراء فقط، '
      'ودون أي إعلانات أو تتبع سلوكي أو بيع للبيانات.\n'
      '٤. لا يحتوي التطبيق على إعلانات طرف ثالث، ولا يطلب أذونات الكاميرا أو الموقع. '
      'إذن الميكروفون (RECORD_AUDIO) مُعطَّل افتراضياً ولا يُطلب إلا اختيارياً بعد تفعيل ولي الأمر '
      '«مدرّب النطق العربي» من لوحة الآباء، لتسجيل مقطع قصير (≤ ٥ ثوانٍ) يُرسَل مشفّراً لتقييم النطق '
      'عبر خادم محمي بـ Firebase App Check ثم يُحذَف فوراً من الذاكرة دون أي تخزين أو صوت مولَّد.\n'
      '٥. جميع عمليات الشراء وإدارة الحساب السحابي والإعدادات محمية خلف «بوابة الآباء» على مستوى التوجيه.\n'
      '٦. يمكن لولي الأمر حذف جميع البيانات المحلية والنسخة السحابية وحساب ولي الأمر في أي وقت عبر '
      '«لوحة تحكم الآباء ← حذف جميع البيانات» (مع تأكيد كلمة المرور للحساب السحابي)، أو عبر صفحة الويب:\n'
      '\u2066$accountDeletionUrl\u2069\n\n'
      'النسخة الكاملة على الويب:\n\u2066$privacyPolicyUrl\u2069\n'
      'للتواصل: \u2066$supportEmail\u2069';

  static const String termsText =
      'شروط وأحكام استخدام تطبيق «فصيح الصغار»:\n\n'
      '١. المحتوى التعليمي مخصص للأطفال من سن ٣ إلى ١٠ سنوات لتعلم القراءة والكتابة العربية.\n'
      '٢. تتوفر أول ٥ وحدات تعليمية (أ، ب، ت، ث، ج) مجاناً بشكل دائم، '
      'وجميع الحروف الـ ٢٨ مفتوحة مجاناً حالياً خلال مرحلة النمو وبناء المجتمع، '
      'وقد تُضاف لاحقاً ميزات متقدمة اختيارية ضمن اشتراك مميز.\n'
      '٣. تُدار الاشتراكات والفوترة والتجديد التلقائي والإلغاء واستعادة المشتريات حصرياً '
      'عبر حساب Google Play الخاص بولي الأمر.\n'
      '٤. إذا توفر عرض تجربة مجانية، يُحتسب من تاريخ التفعيل ويمكن إلغاؤه قبل نهايته '
      'من إعدادات الاشتراكات في المتجر لتجنب الخصم.\n'
      '٥. تتجدد الباقات الشهرية والسنوية تلقائياً ما لم تُلغَ قبل ٢٤ ساعة على الأقل '
      'من نهاية الفترة الحالية.\n\n'
      'للاستفسار والدعم: $supportEmail';

  static Future<void> show(
    BuildContext context, {
    required bool isPrivacy,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            isPrivacy
                ? 'سياسة الخصوصية وحماية الطفل (COPPA)'
                : 'شروط وأحكام الاستخدام',
            style: const TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: SingleChildScrollView(
            child: SelectableText(
              isPrivacy ? privacyText : termsText,
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'إغلاق',
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
