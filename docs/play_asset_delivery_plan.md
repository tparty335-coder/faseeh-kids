# خطة تقسيم Play Asset Delivery (`units_6_to_28`) — فصيح الصغار

> القياس الفعلي بتاريخ 19 ديسمبر 2026 بعد ضغط الـ `1,799` MP3:

| الحزمة | المحتوى | الحجم داخل `assets/` | نوع التسليم |
|---|---|---|---|
| **Base (Install-Time)** | `SHARED` (خطوط، واجهة، مؤثرات، خلفيات) + الوحدات `1–5` (`أ، ب، ت، ث، ج`) | `20.39 MB + 11.54 MB = 31.93 MB` | مُدمج في التحميل الأول |
| **`units_6_to_28`** | الوحدات `6–28` (`ح` إلى `ي` — 23 حرفاً) | **`49.88 MB`** | **`fast-follow`** (تحميل تلقائي بالخلفية فور التثبيت) |

## الأثر المتوقع على متجر Google Play (`arm64-v8a`)
- قبل الضغط وإزالة الحزم: `~123 MB` تنزيل للمستخدم.
- الآن (مُتحقَّق): `~92 MB` تنزيل للمستخدم (`app-release.aab = 138.7 MB` شامل `28.8 MB debugsymbols`).
- بعد تفعيل `units_6_to_28 (fast-follow)`: **`~42 MB`** تنزيل أولي فقط (< `50 MB`!)، مع بقاء جميع الحروف الـ **28 مجانية ومتاحة تلقائياً**.

## خطوات التفعيل الآمن (عند رفع مسار Internal Testing في Google Play Console)
1. إنشاء مجلد `android/units_6_to_28/build.gradle`:
   ```groovy
   plugins { id 'com.android.asset-pack' }
   assetPack {
       packName = "units_6_to_28"
       dynamicDelivery {
           deliveryType = "fast-follow"
       }
   }
   ```
2. إضافة `include ':units_6_to_28'` في `android/settings.gradle` و`assetPacks = [":units_6_to_28"]` في `android/app/build.gradle`.
3. نقل مجلدات الحروف الـ `23` (`ha`..`yaa` داخل `assets/audio/lessons/`, `assets/images/lessons/`, `assets/audio/games/*/`, `assets/images/games/*/`) إلى `android/units_6_to_28/src/main/assets/...` وإزالتها من `pubspec.yaml`.
4. ربط `AssetPackManager` عبر `MethodChannel` داخل `lib/core/services/asset_pack_service.dart` وإضافة محمّل أصول (`File` من مسار الحزمة مع fallback لـ `rootBundle`).
5. التحقق من التنزيل الحقيقي عبر **Play Internal Testing Track** (ملاحظة: لا يعمل تنزيل `fast-follow` من APK مثبّت بـ `adb install`).
