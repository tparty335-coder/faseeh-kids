import 'package:flutter/material.dart';

/// تعريف مقطع كتابة الحرف (Stroke)
class LetterStroke {
  final int index;
  final String label; // "١", "٢", "٣", "٤"
  final Offset start; // Normalized (0.0 to 1.0)
  final Offset end;   // Normalized (0.0 to 1.0)
  final List<Offset> pathPoints; // Normalized path points
  final String hintText;
  final bool isTapOnly;
  final double strokeWidth; // عرض الخط - قابل للتخصيص لكل مقطع

  const LetterStroke({
    required this.index,
    required this.label,
    required this.start,
    required this.end,
    required this.pathPoints,
    required this.hintText,
    this.isTapOnly = false,
    this.strokeWidth = 22.0,
  });
}

/// بيانات مقاطع الحروف العربية ومواضعها بدقة متناهية
class ArabicLetterTracingData {
  static List<LetterStroke> getStrokesForLetter(String letter, {String position = 'isolated'}) {
    // في آخر الكلمة منفصلاً (بعد حرف رافس: قَرَأَ، كِتَاب، شَارِع، مِيَاه، جِرْو)
    // يُرسم الحرف بشكله المنفصل الكامل، وفي وسط الكلمة منفصلاً عما قبله يُرسم بشكل أول الكلمة
    final effectivePos = position == 'end_disconnected'
        ? 'isolated'
        : (position == 'mid_disconnected' ? 'start' : position);
    switch (letter) {
      case 'ب':
        return _getBaaStrokes(effectivePos);
      case 'ت':
        return _getTaaStrokes(effectivePos);
      case 'ث':
        return _getThaaStrokes(effectivePos);
      case 'ج':
        return _getJeemFamilyStrokes(effectivePos, letter: 'ج', dotMode: 'inside');
      case 'ح':
        return _getJeemFamilyStrokes(effectivePos, letter: 'ح', dotMode: 'none');
      case 'خ':
        return _getJeemFamilyStrokes(effectivePos, letter: 'خ', dotMode: 'above');
      case 'د':
        return _getDalFamilyStrokes(effectivePos, letter: 'د', hasDot: false);
      case 'ذ':
        return _getDalFamilyStrokes(effectivePos, letter: 'ذ', hasDot: true);
      case 'ر':
        return _getRaaFamilyStrokes(effectivePos, letter: 'ر', hasDot: false);
      case 'ز':
        return _getRaaFamilyStrokes(effectivePos, letter: 'ز', hasDot: true);
      case 'س':
        return _getSeenFamilyStrokes(effectivePos, letter: 'س', hasThreeDots: false);
      case 'ش':
        return _getSeenFamilyStrokes(effectivePos, letter: 'ش', hasThreeDots: true);
      case 'ص':
        return _getSaadFamilyStrokes(effectivePos, hasDot: false);
      case 'ض':
        return _getSaadFamilyStrokes(effectivePos, hasDot: true);
      case 'ط':
        return _getTaaTFamilyStrokes(effectivePos, hasDot: false);
      case 'ظ':
        return _getTaaTFamilyStrokes(effectivePos, hasDot: true);
      case 'ع':
        return _getAynFamilyStrokes(effectivePos, hasDot: false);
      case 'غ':
        return _getAynFamilyStrokes(effectivePos, hasDot: true);
      case 'ف':
        return _getFaaQaafStrokes(effectivePos, isQaaf: false);
      case 'ق':
        return _getFaaQaafStrokes(effectivePos, isQaaf: true);
      case 'ك':
        return _getKaafStrokes(effectivePos);
      case 'ل':
        return _getLaamStrokes(effectivePos);
      case 'م':
        return _getMeemStrokes(effectivePos);
      case 'ن':
        return _getNoonStrokes(effectivePos);
      case 'ه':
      case 'هـ':
        return _getHaaEndStrokes(effectivePos);
      case 'و':
        return _getWaawStrokes(effectivePos);
      case 'ي':
        return _getYaaStrokes(effectivePos);
      default:
        return _getAlifStrokes(effectivePos);
    }
  }

  // ─── مقاطع حرف الألف (أ) ───────────────────────────────────────────
  //
  //  الألف مكوّنة من جزأين:
  //  ① عصا الألف: خط عمودي من الأعلى للأسفل
  //  ② الهمزة (ء): قوس كبير يبدأ من اليسار، يصعد لليمين ثم ينزل
  //     + ذيل الهمزة: خط أفقي قصير
  //
  //  المقاسات المثالية على لوحة 300×340 px (نسب مئوية):
  //  - الهمزة تمتد من x=0.22 إلى x=0.76 = 54% = 162px (واضحة كفاية)
  //  - الهمزة ارتفاعها من y=0.02 إلى y=0.26 = 24% = 82px
  // ──────────────────────────────────────────────────────────────────────
  static List<LetterStroke> _getAlifStrokes(String position) {

    // ─── الهمزة مشتركة في كل المواضع (فقط موضعها على المحور Y يختلف) ───
    // قوس الهمزة الرئيسي: يبدأ من أسفل-اليسار، يصعد لليمين ثم ينزل
    // هكذا يرسم أطفال المدارس حرف الهمزة:
    // ابدأ من اليسار (منتصف الهمزة)، صعوداً لليمين، ثم دوران لأسفل-اليسار

    if (position == 'middle' || position == 'end') {
      // ─── الألف المتصلة (ـأ) ───
      return [
        // ① خط الاتصال من اليمين لليسار (ـ)
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.86, 0.86),
          end: const Offset(0.50, 0.86),
          pathPoints: const [
            Offset(0.86, 0.86),
            Offset(0.68, 0.86),
            Offset(0.50, 0.86),
          ],
          hintText: '① ابدأ من اليمين واسحب خط الاتصال ⬅️',
          strokeWidth: 20.0,
        ),
        // ② عصا الألف صاعدة للأعلى (ا)
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.50, 0.86),
          end: const Offset(0.50, 0.36),
          pathPoints: const [
            Offset(0.50, 0.86),
            Offset(0.50, 0.69),
            Offset(0.50, 0.52),
            Offset(0.50, 0.36),
          ],
          hintText: '② من النقطة (٢) اصعد بعصا الألف للأعلى ⬆️',
          strokeWidth: 20.0,
        ),
        // ③ قوس الهمزة المفتوح (مطابق للرسم المدرسي ا.jpg)
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.60, 0.08),
          end: const Offset(0.47, 0.21),
          pathPoints: const [
            Offset(0.60, 0.08),
            Offset(0.45, 0.07),
            Offset(0.39, 0.14),
            Offset(0.47, 0.21),
          ],
          hintText: '③ دوّر قوس الهمزة فوق الألف ↶',
          strokeWidth: 15.0,
        ),
        // ④ قاعدة الهمزة الأفقية (من اليمين لليسار بفراغ واضح فوق العصا)
        LetterStroke(
          index: 4,
          label: '٤',
          start: const Offset(0.66, 0.21),
          end: const Offset(0.34, 0.24),
          pathPoints: const [
            Offset(0.66, 0.21),
            Offset(0.50, 0.225),
            Offset(0.34, 0.24),
          ],
          hintText: '④ اسحب خط الهمزة الأفقي لليسار ⬅️',
          strokeWidth: 15.0,
        ),
      ];
    }

    // ─── الألف المنفصلة أو أول الكلمة (أ) — مطابقة لـ ا.jpg ───
    return [
      // ① عصا الألف (من الأعلى إلى الأسفل بفراغ واضح تحت الهمزة)
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.50, 0.36),
        end: const Offset(0.50, 0.90),
        pathPoints: const [
          Offset(0.50, 0.36),
          Offset(0.50, 0.54),
          Offset(0.50, 0.72),
          Offset(0.50, 0.90),
        ],
        hintText: '① ابدأ من أعلى واسحب عصا الألف لأسفل ⬇️',
        strokeWidth: 20.0,
      ),
      // ② قوس الهمزة المفتوح (مطابق لـ ا.jpg)
      LetterStroke(
        index: 2,
        label: '٢',
        start: const Offset(0.60, 0.08),
        end: const Offset(0.47, 0.21),
        pathPoints: const [
          Offset(0.60, 0.08),
          Offset(0.45, 0.07),
          Offset(0.39, 0.14),
          Offset(0.47, 0.21),
        ],
        hintText: '② دوّر قوس الهمزة فوق الألف ↶',
        strokeWidth: 15.0,
      ),
      // ③ قاعدة الهمزة الأفقية (من اليمين لليسار)
      LetterStroke(
        index: 3,
        label: '٣',
        start: const Offset(0.66, 0.21),
        end: const Offset(0.34, 0.24),
        pathPoints: const [
          Offset(0.66, 0.21),
          Offset(0.50, 0.225),
          Offset(0.34, 0.24),
        ],
        hintText: '③ اسحب خط الهمزة الأفقي لليسار ⬅️',
        strokeWidth: 15.0,
      ),
    ];
  }

  // ─── مقاطع حرف الباء ───
  static List<LetterStroke> _getBaaStrokes(String position) {
    // الباء بعد حرف رافس في الوسط = نفس شكل أول الكلمة (بـ)
    if (position == 'mid_disconnected') {
      return _getBaaStrokes('start');
    }
    // الباء بعد حرف رافس في الآخر = نفس شكل المفردة (ب)
    if (position == 'end_disconnected') {
      return _getBaaStrokes('isolated');
    }
    if (position == 'start') {
      // الباء في أول الكلمة (بـ)
      return [
        // 1. السنّة اليمنى هبوطاً
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.80, 0.42),
          end: const Offset(0.80, 0.65),
          pathPoints: [
            const Offset(0.80, 0.42),
            const Offset(0.80, 0.54),
            const Offset(0.80, 0.65),
          ],
          hintText: 'ابدأ من النقطة (١) وانزل بالسنّة اليمنى ⬇️',
        ),
        // 2. خط الاتصال لليسار
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.80, 0.65),
          end: const Offset(0.20, 0.65),
          pathPoints: [
            const Offset(0.80, 0.65),
            const Offset(0.60, 0.65),
            const Offset(0.40, 0.65),
            const Offset(0.20, 0.65),
          ],
          hintText: 'من النقطة (٢) اسحب خط الاتصال لليسار ⬅️',
        ),
        // 3. نقطة الباء
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.50, 0.82),
          end: const Offset(0.50, 0.82),
          pathPoints: [const Offset(0.50, 0.82)],
          hintText: 'اضغط على النقطة (٣) لوضع نقطة الباء •',
          isTapOnly: true,
        ),
      ];
    } else if (position == 'middle') {
      // الباء في وسط الكلمة (ـبـ)
      return [
        // 1. خط الاتصال الأيمن
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.86, 0.65),
          end: const Offset(0.50, 0.65),
          pathPoints: const [
            Offset(0.86, 0.65),
            Offset(0.68, 0.65),
            Offset(0.50, 0.65),
          ],
          hintText: 'ابدأ من النقطة (١) واسحب خط الاتصال ⬅️',
        ),
        // 2. سنّة الباء + خط الاتصال الأيسر (شكل L معكوس بلا رجوع)
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.50, 0.44),
          end: const Offset(0.14, 0.65),
          pathPoints: const [
            Offset(0.50, 0.44),
            Offset(0.50, 0.65),
            Offset(0.32, 0.65),
            Offset(0.14, 0.65),
          ],
          hintText: 'من النقطة (٢) انزل من السنّة ثم اسحب خط الاتصال لليسار ⬅️',
        ),
        // 3. نقطة الباء
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.50, 0.82),
          end: const Offset(0.50, 0.82),
          pathPoints: const [Offset(0.50, 0.82)],
          hintText: 'اضغط على النقطة (٣) لوضع نقطة الباء •',
          isTapOnly: true,
        ),
      ];
    } else if (position == 'end') {
      // الباء في آخر الكلمة متصلة (ـب)
      return [
        // 1. ذراع الاتصال الأيمن فقط (بلا صعود للسنّة)
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.90, 0.65),
          end: const Offset(0.74, 0.65),
          pathPoints: const [
            Offset(0.90, 0.65),
            Offset(0.74, 0.65),
          ],
          hintText: '① اسحب خط الاتصال الأيمن حتى النقطة الصفراء ⬅️',
        ),
        // 2. سنّة يمنى → قاع → سنّة يسرى (مسار U مستمر بلا رجوع)
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.74, 0.44),
          end: const Offset(0.16, 0.44),
          pathPoints: const [
            Offset(0.74, 0.44),
            Offset(0.74, 0.65),
            Offset(0.45, 0.65),
            Offset(0.16, 0.65),
            Offset(0.16, 0.44),
          ],
          hintText: '② ارسم صحن الباء (سنّة يمنى → قاع → سنّة يسرى) ⬅️',
        ),
        // 3. نقطة الباء
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.45, 0.82),
          end: const Offset(0.45, 0.82),
          pathPoints: const [Offset(0.45, 0.82)],
          hintText: '③ اضغط لوضع نقطة الباء بالأسفل •',
          isTapOnly: true,
        ),
      ];
    }

    // الباء الكاملة المنفصلة (ب)
    return [
      // 1. السنّة اليمنى هبوطاً
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.82, 0.45),
        end: const Offset(0.82, 0.65),
        pathPoints: [
          const Offset(0.82, 0.45),
          const Offset(0.82, 0.55),
          const Offset(0.82, 0.65),
        ],
        hintText: 'ابدأ من النقطة (١) وانزل بالسنّة اليمنى ⬇️',
      ),
      // 2. جسم الباء الأفقي
      LetterStroke(
        index: 2,
        label: '٢',
        start: const Offset(0.82, 0.65),
        end: const Offset(0.18, 0.65),
        pathPoints: [
          const Offset(0.82, 0.65),
          const Offset(0.60, 0.65),
          const Offset(0.40, 0.65),
          const Offset(0.18, 0.65),
        ],
        hintText: 'من النقطة (٢) اسحب جسم الباء لليسار ⬅️',
      ),
      // 3. السنّة اليسرى صعوداً
      LetterStroke(
        index: 3,
        label: '٣',
        start: const Offset(0.18, 0.65),
        end: const Offset(0.18, 0.45),
        pathPoints: [
          const Offset(0.18, 0.65),
          const Offset(0.18, 0.55),
          const Offset(0.18, 0.45),
        ],
        hintText: 'من النقطة (٣) ارفع السنّة اليسرى للأعلى ⬆️',
      ),
      // 4. نقطة الباء بالأسفل
      LetterStroke(
        index: 4,
        label: '٤',
        start: const Offset(0.50, 0.82),
        end: const Offset(0.50, 0.82),
        pathPoints: [const Offset(0.50, 0.82)],
        hintText: 'اضغط على النقطة (٤) لوضع نقطة الباء •',
        isTapOnly: true,
      ),
    ];
  }

  // ─── مقاطع حرف التاء (ت) ───
  static List<LetterStroke> _getTaaStrokes(String position) {
    if (position == 'mid_disconnected') {
      return _getTaaStrokes('start');
    }
    if (position == 'end_disconnected') {
      return _getTaaStrokes('isolated');
    }
    if (position == 'start') {
      // التاء في أول الكلمة (تـ)
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.80, 0.46),
          end: const Offset(0.80, 0.68),
          pathPoints: [
            const Offset(0.80, 0.46),
            const Offset(0.80, 0.57),
            const Offset(0.80, 0.68),
          ],
          hintText: 'ابدأ من النقطة (١) وانزل بالسنّة اليمنى للتاء ⬇️',
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.80, 0.68),
          end: const Offset(0.20, 0.68),
          pathPoints: [
            const Offset(0.80, 0.68),
            const Offset(0.60, 0.68),
            const Offset(0.40, 0.68),
            const Offset(0.20, 0.68),
          ],
          hintText: 'من النقطة (٢) اسحب خط الاتصال لليسار ⬅️',
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.58, 0.30),
          end: const Offset(0.58, 0.30),
          pathPoints: [const Offset(0.58, 0.30)],
          hintText: 'اضغط على النقطة (٣) لوضع النقطة الأولى للتاء في الأعلى •',
          isTapOnly: true,
        ),
        LetterStroke(
          index: 4,
          label: '٤',
          start: const Offset(0.44, 0.30),
          end: const Offset(0.44, 0.30),
          pathPoints: [const Offset(0.44, 0.30)],
          hintText: 'اضغط على النقطة (٤) لوضع النقطة الثانية للتاء في الأعلى ••',
          isTapOnly: true,
        ),
      ];
    } else if (position == 'middle') {
      // التاء في وسط الكلمة (ـتـ)
      return [
        // 1. خط الاتصال الأيمن
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.86, 0.68),
          end: const Offset(0.50, 0.68),
          pathPoints: const [
            Offset(0.86, 0.68),
            Offset(0.68, 0.68),
            Offset(0.50, 0.68),
          ],
          hintText: 'ابدأ من النقطة (١) واسحب خط الاتصال الأيمن ⬅️',
        ),
        // 2. سنّة التاء + خط الاتصال الأيسر (شكل L معكوس بلا رجوع)
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.50, 0.46),
          end: const Offset(0.14, 0.68),
          pathPoints: const [
            Offset(0.50, 0.46),
            Offset(0.50, 0.68),
            Offset(0.32, 0.68),
            Offset(0.14, 0.68),
          ],
          hintText: 'من النقطة (٢) انزل من السنّة ثم اسحب خط الاتصال لليسار ⬅️',
        ),
        // 3. النقطة الأولى للتاء
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.57, 0.28),
          end: const Offset(0.57, 0.28),
          pathPoints: const [Offset(0.57, 0.28)],
          hintText: 'اضغط على النقطة (٣) لوضع النقطة الأولى للتاء •',
          isTapOnly: true,
        ),
        // 4. النقطة الثانية للتاء
        LetterStroke(
          index: 4,
          label: '٤',
          start: const Offset(0.43, 0.28),
          end: const Offset(0.43, 0.28),
          pathPoints: const [Offset(0.43, 0.28)],
          hintText: 'اضغط على النقطة (٤) لوضع النقطة الثانية للتاء ••',
          isTapOnly: true,
        ),
      ];
    } else if (position == 'end') {
      // التاء في آخر الكلمة متصلة (ـت)
      return [
        // 1. ذراع الاتصال الأيمن فقط
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.90, 0.68),
          end: const Offset(0.74, 0.68),
          pathPoints: const [
            Offset(0.90, 0.68),
            Offset(0.74, 0.68),
          ],
          hintText: '① اسحب خط الاتصال الأيمن حتى النقطة الصفراء ⬅️',
        ),
        // 2. سنّة يمنى → قاع → سنّة يسرى (مسار U مستمر بلا رجوع)
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.74, 0.46),
          end: const Offset(0.16, 0.46),
          pathPoints: const [
            Offset(0.74, 0.46),
            Offset(0.74, 0.68),
            Offset(0.45, 0.68),
            Offset(0.16, 0.68),
            Offset(0.16, 0.46),
          ],
          hintText: '② ارسم صحن التاء (سنّة يمنى → قاع → سنّة يسرى) ⬅️',
        ),
        // 3. النقطة الأولى
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.53, 0.32),
          end: const Offset(0.53, 0.32),
          pathPoints: const [Offset(0.53, 0.32)],
          hintText: '③ اضغط لوضع النقطة الأولى للتاء •',
          isTapOnly: true,
        ),
        // 4. النقطة الثانية
        LetterStroke(
          index: 4,
          label: '٤',
          start: const Offset(0.37, 0.32),
          end: const Offset(0.37, 0.32),
          pathPoints: const [Offset(0.37, 0.32)],
          hintText: '④ اضغط لوضع النقطة الثانية للتاء ••',
          isTapOnly: true,
        ),
      ];
    }

    // التاء الكاملة المنفصلة (ت)
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.82, 0.48),
        end: const Offset(0.82, 0.68),
        pathPoints: [
          const Offset(0.82, 0.48),
          const Offset(0.82, 0.58),
          const Offset(0.82, 0.68),
        ],
        hintText: 'ابدأ من النقطة (١) وانزل بالسنّة اليمنى لحرف التاء ⬇️',
      ),
      LetterStroke(
        index: 2,
        label: '٢',
        start: const Offset(0.82, 0.68),
        end: const Offset(0.18, 0.68),
        pathPoints: [
          const Offset(0.82, 0.68),
          const Offset(0.60, 0.68),
          const Offset(0.40, 0.68),
          const Offset(0.18, 0.68),
        ],
        hintText: 'من النقطة (٢) اسحب صحن التاء لليسار ⬅️',
      ),
      LetterStroke(
        index: 3,
        label: '٣',
        start: const Offset(0.18, 0.68),
        end: const Offset(0.18, 0.48),
        pathPoints: [
          const Offset(0.18, 0.68),
          const Offset(0.18, 0.58),
          const Offset(0.18, 0.48),
        ],
        hintText: 'من النقطة (٣) ارفع السنّة اليسرى للتاء للأعلى ⬆️',
      ),
      LetterStroke(
        index: 4,
        label: '٤',
        start: const Offset(0.57, 0.32),
        end: const Offset(0.57, 0.32),
        pathPoints: [const Offset(0.57, 0.32)],
        hintText: 'اضغط على النقطة (٤) لوضع النقطة اليمنى للتاء في الأعلى •',
        isTapOnly: true,
      ),
      LetterStroke(
        index: 5,
        label: '٥',
        start: const Offset(0.43, 0.32),
        end: const Offset(0.43, 0.32),
        pathPoints: [const Offset(0.43, 0.32)],
        hintText: 'اضغط على النقطة (٥) لوضع النقطة اليسرى للتاء في الأعلى ••',
        isTapOnly: true,
      ),
    ];
  }

  // ─── مقاطع حرف الثاء (ث) ───
  static List<LetterStroke> _getThaaStrokes(String position) {
    final taaStrokes = _getTaaStrokes(position);
    // استبدال النقطتين بثلاث نقاط في الأعلى
    final bodyStrokes = taaStrokes.where((s) => !s.isTapOnly).map((s) {
      return LetterStroke(
        index: s.index,
        label: s.label,
        start: s.start,
        end: s.end,
        pathPoints: s.pathPoints,
        hintText: s.hintText.replaceAll('التاء', 'الثاء'),
        strokeWidth: s.strokeWidth,
      );
    }).toList();
    const arabicLabels = ['١', '٢', '٣', '٤', '٥', '٦'];
    final n1 = bodyStrokes.length + 1;
    final n2 = bodyStrokes.length + 2;
    final n3 = bodyStrokes.length + 3;
    return [
      ...bodyStrokes,
      LetterStroke(
        index: n1,
        label: arabicLabels[n1 - 1],
        start: const Offset(0.59, 0.30),
        end: const Offset(0.59, 0.30),
        pathPoints: const [Offset(0.59, 0.30)],
        hintText: 'اضغط لوضع النقطة الأولى للثاء •',
        isTapOnly: true,
      ),
      LetterStroke(
        index: n2,
        label: arabicLabels[n2 - 1],
        start: const Offset(0.41, 0.30),
        end: const Offset(0.41, 0.30),
        pathPoints: const [Offset(0.41, 0.30)],
        hintText: 'اضغط لوضع النقطة الثانية للثاء ••',
        isTapOnly: true,
      ),
      LetterStroke(
        index: n3,
        label: arabicLabels[n3 - 1],
        start: const Offset(0.50, 0.17),
        end: const Offset(0.50, 0.17),
        pathPoints: const [Offset(0.50, 0.17)],
        hintText: 'اضغط لوضع النقطة الثالثة للثاء في القمة •••',
        isTapOnly: true,
      ),
    ];
  }

  // ─── مقاطع عائلة الجيم والحاء والخاء (ج / ح / خ) ───
  static List<LetterStroke> _getJeemFamilyStrokes(
    String position, {
    required String letter,
    required String dotMode, // 'inside' | 'none' | 'above'
  }) {
    final name = letter == 'ج' ? 'الجيم' : (letter == 'ح' ? 'الحاء' : 'الخاء');
    final isMid = position == 'middle';
    final isEnd = position == 'end';
    final isJoinedLeft = position == 'start' || isMid || position == 'mid_disconnected';
    final List<LetterStroke> strokes = [];

    if (isJoinedLeft) {
      strokes.add(
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.28, 0.42),
          end: const Offset(0.74, 0.58),
          pathPoints: const [
            Offset(0.28, 0.42),
            Offset(0.46, 0.36),
            Offset(0.64, 0.46),
            Offset(0.74, 0.58),
          ],
          hintText: '① ابدأ من اليسار وارسم حاجب $name نحو اليمين ↷',
        ),
      );
      strokes.add(
        LetterStroke(
          index: 2,
          label: '٢',
          start: isMid ? const Offset(0.90, 0.58) : const Offset(0.74, 0.58),
          end: const Offset(0.16, 0.58),
          pathPoints: isMid
              ? const [
                  Offset(0.90, 0.58),
                  Offset(0.74, 0.58),
                  Offset(0.45, 0.58),
                  Offset(0.16, 0.58),
                ]
              : const [
                  Offset(0.74, 0.58),
                  Offset(0.45, 0.58),
                  Offset(0.16, 0.58),
                ],
          hintText: isMid
              ? '② اسحب خط الاتصال من اليمين إلى اليسار على السطر ⬅️'
              : '② اسحب خط الاتصال على السطر لليسار ⬅️',
        ),
      );
    } else {
      // مفرد (ج) أو آخر الكلمة متصل (ـج)
      if (isEnd) {
        // ـج/ـح/ـخ: ① حاجب من أقصى اليسار→اليمين، ② ذراع اتصال من اليمين→بطن منحنٍ
        strokes.add(
          LetterStroke(
            index: 1,
            label: '١',
            start: const Offset(0.28, 0.34),
            end: const Offset(0.72, 0.38),
            pathPoints: const [
              Offset(0.28, 0.34),
              Offset(0.50, 0.26),
              Offset(0.72, 0.38),
            ],
            hintText: '① ابدأ من أقصى اليسار وارسم حاجب $name نحو اليمين ↷',
          ),
        );
        strokes.add(
          LetterStroke(
            index: 2,
            label: '٢',
            start: const Offset(0.90, 0.38),
            end: const Offset(0.66, 0.85),
            pathPoints: const [
              Offset(0.90, 0.38),
              Offset(0.72, 0.38),
              Offset(0.44, 0.50),
              Offset(0.30, 0.67),
              Offset(0.42, 0.85),
              Offset(0.66, 0.85),
            ],
            hintText: '② اسحب ذراع الاتصال ثم انزل ببطن $name المقوّس ↶',
          ),
        );
      } else {
        // مفرد (ج)
        strokes.add(
          LetterStroke(
            index: 1,
            label: '١',
            start: const Offset(0.28, 0.32),
            end: const Offset(0.72, 0.38),
            pathPoints: const [
              Offset(0.28, 0.32),
              Offset(0.50, 0.28),
              Offset(0.72, 0.38),
            ],
            hintText: '① ارسم حاجب $name في الأعلى ↷',
          ),
        );
        strokes.add(
          LetterStroke(
            index: 2,
            label: '٢',
            start: const Offset(0.72, 0.38),
            end: const Offset(0.66, 0.85),
            pathPoints: const [
              Offset(0.72, 0.38),
              Offset(0.44, 0.50),
              Offset(0.30, 0.67),
              Offset(0.42, 0.85),
              Offset(0.66, 0.85),
            ],
            hintText: '② انزل ببطن $name المقوّس للأسفل ↶',
          ),
        );
      }
    }

    if (dotMode == 'inside') {
      final dotPos = isJoinedLeft ? const Offset(0.50, 0.77) : const Offset(0.54, 0.66);
      strokes.add(
        LetterStroke(
          index: 3,
          label: '٣',
          start: dotPos,
          end: dotPos,
          pathPoints: [dotPos],
          hintText: '③ اضغط لوضع نقطة الجيم •',
          isTapOnly: true,
        ),
      );
    } else if (dotMode == 'above') {
      final dotPos = isJoinedLeft ? const Offset(0.50, 0.21) : const Offset(0.50, 0.14);
      strokes.add(
        LetterStroke(
          index: 3,
          label: '٣',
          start: dotPos,
          end: dotPos,
          pathPoints: [dotPos],
          hintText: '③ اضغط لوضع نقطة الخاء في الأعلى •',
          isTapOnly: true,
        ),
      );
    }
    return strokes;
  }

  // ─── مقاطع عائلة الدال والذال (د / ذ) ───
  static List<LetterStroke> _getDalFamilyStrokes(
    String position, {
    required String letter,
    required bool hasDot,
  }) {
    final name = hasDot ? 'الذال' : 'الدال';
    final isConnectedRight = position == 'middle' || position == 'end';
    final List<LetterStroke> strokes = [
      if (isConnectedRight)
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.88, 0.68),
          end: const Offset(0.68, 0.68),
          pathPoints: const [
            Offset(0.88, 0.68),
            Offset(0.78, 0.68),
            Offset(0.68, 0.68),
          ],
          hintText: '① اسحب خط الاتصال الأيمن على السطر ⬅️',
        ),
      LetterStroke(
        index: isConnectedRight ? 2 : 1,
        label: isConnectedRight ? '٢' : '١',
        start: Offset(isConnectedRight ? 0.56 : 0.60, 0.34),
        end: Offset(isConnectedRight ? 0.68 : 0.74, 0.68),
        pathPoints: isConnectedRight
            ? const [
                Offset(0.56, 0.34),
                Offset(0.64, 0.50),
                Offset(0.68, 0.68),
              ]
            : const [
                Offset(0.60, 0.34),
                Offset(0.70, 0.50),
                Offset(0.74, 0.68),
              ],
        hintText: 'ابدأ من أعلى وانزل بظهر $name المائل ⬇️',
      ),
      LetterStroke(
        index: isConnectedRight ? 3 : 2,
        label: isConnectedRight ? '٣' : '٢',
        start: Offset(isConnectedRight ? 0.68 : 0.74, 0.68),
        end: Offset(isConnectedRight ? 0.24 : 0.28, 0.68),
        pathPoints: isConnectedRight
            ? const [
                Offset(0.68, 0.68),
                Offset(0.46, 0.68),
                Offset(0.24, 0.68),
              ]
            : const [
                Offset(0.74, 0.68),
                Offset(0.51, 0.68),
                Offset(0.28, 0.68),
              ],
        hintText: 'اسحب قاعدة $name على السطر لليسار ⬅️',
      ),
    ];
    if (hasDot) {
      final dotIdx = strokes.length + 1;
      const labels = ['١', '٢', '٣', '٤'];
      final dotPt = Offset(isConnectedRight ? 0.54 : 0.58, 0.18);
      strokes.add(
        LetterStroke(
          index: dotIdx,
          label: labels[dotIdx - 1],
          start: dotPt,
          end: dotPt,
          pathPoints: [dotPt],
          hintText: 'اضغط لوضع نقطة الذال في الأعلى •',
          isTapOnly: true,
        ),
      );
    }
    return strokes;
  }

  // ─── مقاطع عائلة الراء والزاي (ر / ز) ───
  static List<LetterStroke> _getRaaFamilyStrokes(
    String position, {
    required String letter,
    required bool hasDot,
  }) {
    final name = hasDot ? 'الزاي' : 'الراء';
    final isConnectedRight = position == 'middle' || position == 'end';
    final List<LetterStroke> strokes = [
      if (isConnectedRight)
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.88, 0.54),
          end: const Offset(0.64, 0.54),
          pathPoints: const [
            Offset(0.88, 0.54),
            Offset(0.76, 0.54),
            Offset(0.64, 0.54),
          ],
          hintText: '① اسحب خط الاتصال الأيمن على السطر ⬅️',
        ),
      LetterStroke(
        index: isConnectedRight ? 2 : 1,
        label: isConnectedRight ? '٢' : '١',
        start: const Offset(0.64, 0.36),
        end: const Offset(0.62, 0.56),
        pathPoints: const [
          Offset(0.64, 0.36),
          Offset(0.64, 0.46),
          Offset(0.62, 0.56),
        ],
        hintText: 'ابدأ بسنّة $name من الأعلى للأسفل ⬇️',
      ),
      LetterStroke(
        index: isConnectedRight ? 3 : 2,
        label: isConnectedRight ? '٣' : '٢',
        start: const Offset(0.62, 0.56),
        end: const Offset(0.24, 0.84),
        pathPoints: const [
          Offset(0.62, 0.56),
          Offset(0.50, 0.72),
          Offset(0.36, 0.81),
          Offset(0.24, 0.84),
        ],
        hintText: 'اسحب ذيل $name المقوّس تحت السطر لليسار ↙️',
      ),
    ];
    if (hasDot) {
      final dotIdx = strokes.length + 1;
      const labels = ['١', '٢', '٣', '٤'];
      strokes.add(
        LetterStroke(
          index: dotIdx,
          label: labels[dotIdx - 1],
          start: const Offset(0.64, 0.17),
          end: const Offset(0.64, 0.17),
          pathPoints: const [Offset(0.64, 0.17)],
          hintText: 'اضغط لوضع نقطة الزاي في الأعلى •',
          isTapOnly: true,
        ),
      );
    }
    return strokes;
  }

  // ─── مقاطع عائلة السين والشين (س / ش) — مطابقة لـ س.jpg و ش.jpg ───
  static List<LetterStroke> _getSeenFamilyStrokes(
    String position, {
    required String letter,
    required bool hasThreeDots,
  }) {
    final name = hasThreeDots ? 'الشين' : 'السين';
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isFlatTail = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    final List<LetterStroke> strokes = [];
    if (isMidOrEnd) {
      strokes.add(
        const LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.94, 0.58),
          end: Offset(0.84, 0.56),
          pathPoints: [
            Offset(0.94, 0.58),
            Offset(0.84, 0.56),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 17.5,
        ),
      );
    }
    final cup1Idx = isMidOrEnd ? 2 : 1;
    final cup2Idx = isMidOrEnd ? 3 : 2;
    final tailIdx = isMidOrEnd ? 4 : 3;
    const numerals = ['١', '٢', '٣', '٤', '٥', '٦', '٧'];
    const circNums = ['①', '②', '③', '④', '⑤', '⑥', '⑦'];
    strokes.addAll([
      LetterStroke(
        index: cup1Idx,
        label: numerals[cup1Idx - 1],
        start: const Offset(0.85, 0.37),
        end: const Offset(0.68, 0.37),
        pathPoints: const [
          Offset(0.85, 0.37),
          Offset(0.84, 0.51),
          Offset(0.80, 0.58),
          Offset(0.74, 0.58),
          Offset(0.70, 0.51),
          Offset(0.68, 0.37),
        ],
        hintText: '${circNums[cup1Idx - 1]} ارسم السنّة الأولى لحرف $name ∪',
        strokeWidth: 17.5,
      ),
      LetterStroke(
        index: cup2Idx,
        label: numerals[cup2Idx - 1],
        start: const Offset(0.68, 0.37),
        end: const Offset(0.51, 0.37),
        pathPoints: const [
          Offset(0.68, 0.37),
          Offset(0.67, 0.51),
          Offset(0.63, 0.58),
          Offset(0.57, 0.58),
          Offset(0.53, 0.51),
          Offset(0.51, 0.37),
        ],
        hintText: '${circNums[cup2Idx - 1]} ارسم السنّة الثانية لحرف $name ∪',
        strokeWidth: 17.5,
      ),
      LetterStroke(
        index: tailIdx,
        label: numerals[tailIdx - 1],
        start: const Offset(0.51, 0.37),
        end: isFlatTail ? const Offset(0.14, 0.58) : const Offset(0.16, 0.52),
        pathPoints: isFlatTail
            ? const [
                Offset(0.51, 0.37),
                Offset(0.50, 0.58),
                Offset(0.32, 0.58),
                Offset(0.14, 0.58),
              ]
            : const [
                Offset(0.51, 0.37),
                Offset(0.50, 0.58),
                Offset(0.45, 0.78),
                Offset(0.30, 0.84),
                Offset(0.17, 0.74),
                Offset(0.16, 0.52),
              ],
        hintText: isFlatTail
            ? '${circNums[tailIdx - 1]} ارسم السنّة الثالثة ثم اسحب خط الاتصال لليسار ⬅️'
            : '${circNums[tailIdx - 1]} ارسم السنّة الثالثة ثم كأس $name العميق وصعوداً ↶',
        strokeWidth: 18.0,
      ),
    ]);
    if (hasThreeDots) {
      final dotBase = isMidOrEnd ? 5 : 4;
      strokes.addAll([
        LetterStroke(
          index: dotBase,
          label: numerals[dotBase - 1],
          start: const Offset(0.75, 0.23),
          end: const Offset(0.75, 0.23),
          pathPoints: const [Offset(0.75, 0.23)],
          hintText: '${circNums[dotBase - 1]} اضغط لوضع النقطة الأولى للشين •',
          isTapOnly: true,
        ),
        LetterStroke(
          index: dotBase + 1,
          label: numerals[dotBase],
          start: const Offset(0.57, 0.23),
          end: const Offset(0.57, 0.23),
          pathPoints: const [Offset(0.57, 0.23)],
          hintText: '${circNums[dotBase]} اضغط لوضع النقطة الثانية للشين ••',
          isTapOnly: true,
        ),
        LetterStroke(
          index: dotBase + 2,
          label: numerals[dotBase + 1],
          start: const Offset(0.66, 0.11),
          end: const Offset(0.66, 0.11),
          pathPoints: const [Offset(0.66, 0.11)],
          hintText: '${circNums[dotBase + 1]} اضغط لوضع النقطة الثالثة للشين •••',
          isTapOnly: true,
        ),
      ]);
    }
    return strokes;
  }

  // ─── مقاطع عائلة الصاد والضاد (ص / ض) — مطابقة لـ ص.jpg بعين بيضاوية واسعة ───
  static List<LetterStroke> _getSaadFamilyStrokes(String position, {required bool hasDot}) {
    final name = hasDot ? 'الضاد' : 'الصاد';
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isFlatTail = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    final List<LetterStroke> strokes = [];
    if (isMidOrEnd) {
      strokes.addAll([
        const LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.92, 0.62),
          end: Offset(0.80, 0.62),
          pathPoints: [
            Offset(0.92, 0.62),
            Offset(0.80, 0.62),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.44, 0.58),
          end: const Offset(0.44, 0.62),
          pathPoints: const [
            Offset(0.44, 0.58),
            Offset(0.54, 0.40),
            Offset(0.68, 0.34),
            Offset(0.80, 0.44),
            Offset(0.80, 0.62),
            Offset(0.44, 0.62),
          ],
          hintText: '② ارسم رأس $name البيضاوي صعوداً لليمين ثم للسطر ↶',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.44, 0.42),
          end: isFlatTail ? const Offset(0.14, 0.62) : const Offset(0.15, 0.52),
          pathPoints: isFlatTail
              ? const [
                  Offset(0.44, 0.42),
                  Offset(0.44, 0.62),
                  Offset(0.29, 0.62),
                  Offset(0.14, 0.62),
                ]
              : const [
                  Offset(0.44, 0.42),
                  Offset(0.44, 0.62),
                  Offset(0.39, 0.82),
                  Offset(0.26, 0.85),
                  Offset(0.15, 0.72),
                  Offset(0.15, 0.52),
                ],
          hintText: isFlatTail
              ? '③ ارسم سنّة $name ثم اسحب خط الاتصال ⬅️'
              : '③ ارسم سنّة $name ثم الكأس العميق وصعوداً ↶',
          strokeWidth: 18.0,
        ),
      ]);
    } else {
      strokes.addAll([
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.47, 0.56),
          end: const Offset(0.46, 0.62),
          pathPoints: const [
            Offset(0.47, 0.56),
            Offset(0.58, 0.40),
            Offset(0.74, 0.34),
            Offset(0.85, 0.44),
            Offset(0.85, 0.62),
            Offset(0.46, 0.62),
          ],
          hintText: '① ارسم رأس $name البيضاوي صعوداً لليمين ثم للسطر ↶',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.46, 0.42),
          end: isFlatTail ? const Offset(0.14, 0.62) : const Offset(0.15, 0.52),
          pathPoints: isFlatTail
              ? const [
                  Offset(0.46, 0.42),
                  Offset(0.46, 0.62),
                  Offset(0.30, 0.62),
                  Offset(0.14, 0.62),
                ]
              : const [
                  Offset(0.46, 0.42),
                  Offset(0.46, 0.62),
                  Offset(0.41, 0.82),
                  Offset(0.27, 0.85),
                  Offset(0.15, 0.72),
                  Offset(0.15, 0.52),
                ],
          hintText: isFlatTail
              ? '② ارسم سنّة $name ثم اسحب خط الاتصال ⬅️'
              : '② ارسم سنّة $name ثم الكأس العميق وصعوداً ↶',
          strokeWidth: 18.0,
        ),
      ]);
    }
    if (hasDot) {
      strokes.add(LetterStroke(
        index: isMidOrEnd ? 4 : 3,
        label: isMidOrEnd ? '٤' : '٣',
        start: const Offset(0.68, 0.17),
        end: const Offset(0.68, 0.17),
        pathPoints: const [Offset(0.68, 0.17)],
        hintText: '${isMidOrEnd ? '④' : '③'} اضغط لوضع نقطة الضاد فوق الحرف •',
        isTapOnly: true,
      ));
    }
    return strokes;
  }

  // ─── مقاطع عائلة الطاء والظاء (ط / ظ) — عين بيضاوية واضحة ───
  static List<LetterStroke> _getTaaTFamilyStrokes(String position, {required bool hasDot}) {
    final name = hasDot ? 'الظاء' : 'الطاء';
    final isMidOrEnd = position == 'middle' || position == 'end';
    final hasTail = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    final List<LetterStroke> strokes = [];
    if (isMidOrEnd) {
      strokes.addAll([
        const LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.92, 0.66),
          end: Offset(0.78, 0.66),
          pathPoints: [
            Offset(0.92, 0.66),
            Offset(0.78, 0.66),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.42, 0.62),
          end: hasTail ? const Offset(0.14, 0.66) : const Offset(0.26, 0.66),
          pathPoints: [
            const Offset(0.42, 0.62),
            const Offset(0.52, 0.43),
            const Offset(0.67, 0.37),
            const Offset(0.78, 0.48),
            const Offset(0.78, 0.66),
            const Offset(0.42, 0.66),
            hasTail ? const Offset(0.14, 0.66) : const Offset(0.26, 0.66),
          ],
          hintText: '② ارسم قوس $name البيضاوي ثم اسحبه على السطر ⬅️',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.44, 0.13),
          end: const Offset(0.44, 0.66),
          pathPoints: const [
            Offset(0.44, 0.13),
            Offset(0.44, 0.40),
            Offset(0.44, 0.66),
          ],
          hintText: '③ اسحب الألف العمودية للأسفل فوق $name ⬇️',
          strokeWidth: 18.0,
        ),
      ]);
    } else {
      strokes.addAll([
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.44, 0.66),
          end: hasTail ? const Offset(0.14, 0.66) : const Offset(0.26, 0.66),
          pathPoints: [
            const Offset(0.44, 0.66),
            const Offset(0.55, 0.44),
            const Offset(0.73, 0.37),
            const Offset(0.84, 0.48),
            const Offset(0.82, 0.66),
            const Offset(0.44, 0.66),
            hasTail ? const Offset(0.14, 0.66) : const Offset(0.26, 0.66),
          ],
          hintText: '① ارسم قوس $name البيضاوي ثم اسحبه على السطر ⬅️',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.46, 0.13),
          end: const Offset(0.46, 0.66),
          pathPoints: const [
            Offset(0.46, 0.13),
            Offset(0.46, 0.40),
            Offset(0.46, 0.66),
          ],
          hintText: '② اسحب الألف العمودية للأسفل فوق $name ⬇️',
          strokeWidth: 18.0,
        ),
      ]);
    }
    if (hasDot) {
      strokes.add(LetterStroke(
        index: isMidOrEnd ? 4 : 3,
        label: isMidOrEnd ? '٤' : '٣',
        start: const Offset(0.72, 0.20),
        end: const Offset(0.72, 0.20),
        pathPoints: const [Offset(0.72, 0.20)],
        hintText: '${isMidOrEnd ? '④' : '③'} اضغط لوضع نقطة الظاء على اليمين •',
        isTapOnly: true,
      ));
    }
    return strokes;
  }

  // ─── مقاطع عائلة العين والغين (ع / غ) ───
  static List<LetterStroke> _getAynFamilyStrokes(String position, {required bool hasDot}) {
    final name = hasDot ? 'الغين' : 'العين';
    final List<LetterStroke> strokes = [];
    if (position == 'isolated' || position == 'end_disconnected') {
      strokes.addAll([
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.68, 0.34),
          end: const Offset(0.58, 0.54),
          pathPoints: const [
            Offset(0.68, 0.34),
            Offset(0.52, 0.30),
            Offset(0.42, 0.42),
            Offset(0.58, 0.54),
          ],
          hintText: '① ارسم النصف دائرة الصغيرة للعين من اليمين ↶',
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.58, 0.54),
          end: const Offset(0.74, 0.80),
          pathPoints: const [
            Offset(0.58, 0.54),
            Offset(0.36, 0.64),
            Offset(0.34, 0.80),
            Offset(0.56, 0.86),
            Offset(0.74, 0.80),
          ],
          hintText: '② أكمل القوس الكبير لأسفل نحو اليمين ↷',
        ),
      ]);
    } else if (position == 'start' || position == 'mid_disconnected') {
      strokes.add(LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.68, 0.36),
        end: const Offset(0.18, 0.60),
        pathPoints: const [
          Offset(0.68, 0.36),
          Offset(0.50, 0.34),
          Offset(0.42, 0.48),
          Offset(0.58, 0.60),
          Offset(0.18, 0.60),
        ],
        hintText: '① ارسم رأس $name ثم خط الاتصال على السطر ⬅️',
      ));
    } else {
      // middle or end (مثلث مقلوب واسع بفتحة واضحة)
      strokes.add(LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.88, 0.60),
        end: position == 'end' ? const Offset(0.74, 0.80) : const Offset(0.16, 0.60),
        pathPoints: position == 'end'
            ? const [
                Offset(0.88, 0.60),
                Offset(0.66, 0.60),
                Offset(0.44, 0.32),
                Offset(0.72, 0.32),
                Offset(0.56, 0.60),
                Offset(0.36, 0.70),
                Offset(0.36, 0.82),
                Offset(0.58, 0.86),
                Offset(0.74, 0.80),
              ]
            : const [
                Offset(0.88, 0.60),
                Offset(0.66, 0.60),
                Offset(0.44, 0.32),
                Offset(0.72, 0.32),
                Offset(0.54, 0.60),
                Offset(0.16, 0.60),
              ],
        hintText: '① اسحب من اليمين، اصعد للمثلث المقلوب ثم أكمل $name ⬅️',
        strokeWidth: 17.5,
      ));
    }
    if (hasDot) {
      strokes.add(LetterStroke(
        index: strokes.length + 1,
        label: strokes.length == 1 ? '٢' : '٣',
        start: const Offset(0.57, 0.16),
        end: const Offset(0.57, 0.16),
        pathPoints: const [Offset(0.57, 0.16)],
        hintText: 'اضغط لوضع نقطة الغين في الأعلى •',
        isTapOnly: true,
      ));
    }
    return strokes;
  }

  // ─── مقاطع الفاء والقاف (ف / ق) — رأس دائري مفتوح وواضح ───
  static List<LetterStroke> _getFaaQaafStrokes(String position, {required bool isQaaf}) {
    final name = isQaaf ? 'القاف' : 'الفاء';
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isLineTail = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    final List<LetterStroke> strokes = [
      LetterStroke(
        index: 1,
        label: '١',
        start: isMidOrEnd ? const Offset(0.90, 0.62) : const Offset(0.76, 0.44),
        end: isLineTail ? const Offset(0.16, 0.62) : const Offset(0.18, 0.50),
        pathPoints: [
          if (isMidOrEnd) const Offset(0.90, 0.62),
          if (isMidOrEnd) const Offset(0.74, 0.62),
          const Offset(0.77, 0.44),
          const Offset(0.69, 0.30),
          const Offset(0.55, 0.32),
          const Offset(0.51, 0.46),
          const Offset(0.61, 0.56),
          const Offset(0.75, 0.50),
          const Offset(0.74, 0.62),
          if (isLineTail) const Offset(0.16, 0.62)
          else if (isQaaf) ...[
            const Offset(0.70, 0.80),
            const Offset(0.46, 0.86),
            const Offset(0.24, 0.76),
            const Offset(0.18, 0.50),
          ] else ...[
            const Offset(0.34, 0.62),
            const Offset(0.18, 0.50),
          ],
        ],
        hintText: isQaaf
            ? '① لف رأس القاف ثم ارسم الكأس العميق ↶'
            : '① لف رأس الفاء ثم اسحب الطبق على السطر ⬅️',
        strokeWidth: 16.5,
      ),
    ];
    if (isQaaf) {
      strokes.addAll(const [
        LetterStroke(
          index: 2,
          label: '٢',
          start: Offset(0.74, 0.14),
          end: Offset(0.74, 0.14),
          pathPoints: [Offset(0.74, 0.14)],
          hintText: '② اضغط لوضع النقطة الأولى للقاف •',
          isTapOnly: true,
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: Offset(0.56, 0.14),
          end: Offset(0.56, 0.14),
          pathPoints: [Offset(0.56, 0.14)],
          hintText: '③ اضغط لوضع النقطة الثانية للقاف ••',
          isTapOnly: true,
        ),
      ]);
    } else {
      strokes.add(LetterStroke(
        index: 2,
        label: '٢',
        start: const Offset(0.64, 0.14),
        end: const Offset(0.64, 0.14),
        pathPoints: const [Offset(0.64, 0.14)],
        hintText: '② اضغط لوضع نقطة $name في الأعلى •',
        isTapOnly: true,
      ));
    }
    return strokes;
  }

  // ─── مقاطع حرف الكاف (ك) ───
  static List<LetterStroke> _getKaafStrokes(String position) {
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isJoinedLeft = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    if (isJoinedLeft) {
      return [
        if (isMidOrEnd)
          const LetterStroke(
            index: 1,
            label: '١',
            start: Offset(0.90, 0.64),
            end: Offset(0.64, 0.64),
            pathPoints: [
              Offset(0.90, 0.64),
              Offset(0.77, 0.64),
              Offset(0.64, 0.64),
            ],
            hintText: '① اسحب خط الاتصال الأيمن على السطر ⬅️',
            strokeWidth: 18.0,
          ),
        LetterStroke(
          index: isMidOrEnd ? 2 : 1,
          label: isMidOrEnd ? '٢' : '١',
          start: const Offset(0.74, 0.22),
          end: const Offset(0.64, 0.56),
          pathPoints: const [
            Offset(0.74, 0.22),
            Offset(0.42, 0.36),
            Offset(0.64, 0.56),
          ],
          hintText: 'ارسم خط الكاف المائل من الأعلى للداخل ↙️',
          strokeWidth: 18.0,
        ),
        LetterStroke(
          index: isMidOrEnd ? 3 : 2,
          label: isMidOrEnd ? '٣' : '٢',
          start: const Offset(0.64, 0.56),
          end: const Offset(0.16, 0.64),
          pathPoints: const [
            Offset(0.64, 0.56),
            Offset(0.64, 0.64),
            Offset(0.16, 0.64),
          ],
          hintText: 'انزل للسطر واسحب خط الاتصال لليسار ⬅️',
          strokeWidth: 18.0,
        ),
      ];
    }
    if (isMidOrEnd) {
      // ـك: ① ذراع اتصال أيمن، ② عصا نازلة من الأعلى→القاعدة→رفع الطرف، ③ همزة
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.90, 0.68),
          end: const Offset(0.74, 0.68),
          pathPoints: const [
            Offset(0.90, 0.68),
            Offset(0.74, 0.68),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 18.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.74, 0.18),
          end: const Offset(0.18, 0.54),
          pathPoints: const [
            Offset(0.74, 0.18),
            Offset(0.74, 0.68),
            Offset(0.28, 0.68),
            Offset(0.18, 0.54),
          ],
          hintText: '② انزل بعصا الكاف ثم اسحب القاعدة لليسار وارفع الطرف ⬅️',
          strokeWidth: 18.5,
        ),
        const LetterStroke(
          index: 3,
          label: '٣',
          start: Offset(0.54, 0.28),
          end: Offset(0.36, 0.47),
          pathPoints: [
            Offset(0.54, 0.28),
            Offset(0.40, 0.35),
            Offset(0.54, 0.41),
            Offset(0.36, 0.47),
          ],
          hintText: '③ ارسم الهمزة الصغيرة داخل الكاف ✍️',
          strokeWidth: 13.5,
        ),
      ];
    }
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.74, 0.18),
        end: const Offset(0.18, 0.54),
        pathPoints: const [
          Offset(0.74, 0.18),
          Offset(0.74, 0.68),
          Offset(0.28, 0.68),
          Offset(0.18, 0.54),
        ],
        hintText: '① انزل عمودياً ثم اسحب القاعدة لليسار وارفع الطرف ⬅️',
        strokeWidth: 18.5,
      ),
      const LetterStroke(
        index: 2,
        label: '٢',
        start: Offset(0.54, 0.28),
        end: Offset(0.36, 0.47),
        pathPoints: [
          Offset(0.54, 0.28),
          Offset(0.40, 0.35),
          Offset(0.54, 0.41),
          Offset(0.36, 0.47),
        ],
        hintText: '② ارسم الهمزة الصغيرة داخل الكاف ✍️',
        strokeWidth: 13.5,
      ),
    ];
  }

  // ─── مقاطع حرف اللام (ل) ───
  static List<LetterStroke> _getLaamStrokes(String position) {
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isJoinedLeft = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    if (isMidOrEnd) {
      // ـل/ـلـ: ① ذراع اتصال أيمن، ② عصا نازلة من الأعلى ثم ذيل (بلا رجوع)
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.84, 0.58),
          end: const Offset(0.64, 0.58),
          pathPoints: const [
            Offset(0.84, 0.58),
            Offset(0.64, 0.58),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.64, 0.18),
          end: isJoinedLeft ? const Offset(0.20, 0.58) : const Offset(0.28, 0.56),
          pathPoints: [
            const Offset(0.64, 0.18),
            const Offset(0.64, 0.58),
            if (isJoinedLeft) const Offset(0.20, 0.58)
            else ...const [
              Offset(0.60, 0.78),
              Offset(0.44, 0.80),
              Offset(0.30, 0.72),
              Offset(0.28, 0.56),
            ],
          ],
          hintText: isJoinedLeft
              ? '② انزل بعصا اللام ثم اسحبها لليسار ⬅️'
              : '② انزل بعصا اللام ثم اصنع الكأس واصعد قليلاً ↶',
        ),
      ];
    }
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.64, 0.18),
        end: isJoinedLeft ? const Offset(0.20, 0.58) : const Offset(0.28, 0.56),
        pathPoints: [
          const Offset(0.64, 0.18),
          const Offset(0.64, 0.58),
          if (isJoinedLeft) const Offset(0.20, 0.58)
          else ...const [
            Offset(0.60, 0.78),
            Offset(0.44, 0.80),
            Offset(0.30, 0.72),
            Offset(0.28, 0.56),
          ],
        ],
        hintText: isJoinedLeft
            ? '① اسحب عصا اللام للسطر ثم لليسار ⬅️'
            : '① انزل بعصا اللام ثم اصنع الكأس واصعد قليلاً ↶',
      ),
    ];
  }

  // ─── مقاطع حرف الميم (م) — مطابقة لـ م.jpg بدائرة واضحة مفتوحة ───
  static List<LetterStroke> _getMeemStrokes(String position) {
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isJoinedLeft = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    if (isJoinedLeft && isMidOrEnd) {
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.90, 0.62),
          end: Offset(0.76, 0.62),
          pathPoints: [
            Offset(0.90, 0.62),
            Offset(0.76, 0.62),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 16.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: Offset(0.46, 0.60),
          end: Offset(0.15, 0.62),
          pathPoints: [
            Offset(0.46, 0.60),
            Offset(0.46, 0.40),
            Offset(0.62, 0.30),
            Offset(0.76, 0.40),
            Offset(0.76, 0.62),
            Offset(0.46, 0.62),
            Offset(0.15, 0.62),
          ],
          hintText: '② لف دائرة الميم ثم اسحب لليسار ⬅️',
          strokeWidth: 16.5,
        ),
      ];
    }
    if (isJoinedLeft) {
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.46, 0.60),
          end: Offset(0.15, 0.62),
          pathPoints: [
            Offset(0.46, 0.60),
            Offset(0.46, 0.40),
            Offset(0.62, 0.30),
            Offset(0.78, 0.40),
            Offset(0.78, 0.62),
            Offset(0.46, 0.62),
            Offset(0.15, 0.62),
          ],
          hintText: '① لف دائرة الميم الواضحة ثم اسحبها على السطر ⬅️',
          strokeWidth: 16.5,
        ),
      ];
    }
    if (isMidOrEnd) {
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.90, 0.58),
          end: Offset(0.78, 0.58),
          pathPoints: [
            Offset(0.90, 0.58),
            Offset(0.78, 0.58),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          strokeWidth: 17.5,
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: Offset(0.48, 0.54),
          end: Offset(0.24, 0.88),
          pathPoints: [
            Offset(0.48, 0.54),
            Offset(0.48, 0.34),
            Offset(0.63, 0.22),
            Offset(0.78, 0.34),
            Offset(0.78, 0.58),
            Offset(0.50, 0.58),
            Offset(0.32, 0.58),
            Offset(0.24, 0.68),
            Offset(0.24, 0.88),
          ],
          hintText: '② لف دائرة الميم ثم انزل بالذيل للأسفل ⬇️',
          strokeWidth: 17.5,
        ),
      ];
    }
    return const [
      LetterStroke(
        index: 1,
        label: '١',
        start: Offset(0.48, 0.52),
        end: Offset(0.24, 0.88),
        pathPoints: [
          Offset(0.48, 0.52),
          Offset(0.48, 0.32),
          Offset(0.64, 0.22),
          Offset(0.80, 0.32),
          Offset(0.80, 0.54),
          Offset(0.64, 0.58),
          Offset(0.32, 0.58),
          Offset(0.24, 0.66),
          Offset(0.24, 0.88),
        ],
        hintText: '① لف دائرة الميم ثم اسحبها لليسار وانزل بالذيل ⬇️',
        strokeWidth: 17.5,
      ),
    ];
  }

  // ─── مقاطع حرف النون (ن) ───
  static List<LetterStroke> _getNoonStrokes(String position) {
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isJoinedLeft = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    if (isMidOrEnd && isJoinedLeft) {
      // ـنـ (وسط): ① ذراع اتصال أيمن، ② سنّة + خط اتصال أيسر، ③ نقطة
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.88, 0.62),
          end: const Offset(0.68, 0.62),
          pathPoints: const [
            Offset(0.88, 0.62),
            Offset(0.68, 0.62),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.68, 0.44),
          end: const Offset(0.18, 0.62),
          pathPoints: const [
            Offset(0.68, 0.44),
            Offset(0.68, 0.62),
            Offset(0.18, 0.62),
          ],
          hintText: '② ارسم سنّة النون ثم خط الاتصال لليسار ⬅️',
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.68, 0.25),
          end: const Offset(0.68, 0.25),
          pathPoints: const [Offset(0.68, 0.25)],
          hintText: '③ اضغط لوضع نقطة النون في الأعلى •',
          isTapOnly: true,
        ),
      ];
    }
    if (position == 'end') {
      // ـن (نهاية متصلة): ① ذراع اتصال أيمن، ② كأس النون المنحني وصعوداً، ③ نقطة
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.88, 0.62),
          end: const Offset(0.68, 0.62),
          pathPoints: const [
            Offset(0.88, 0.62),
            Offset(0.68, 0.62),
          ],
          hintText: '① اسحب خط الاتصال الأيمن ⬅️',
        ),
        LetterStroke(
          index: 2,
          label: '٢',
          start: const Offset(0.68, 0.42),
          end: const Offset(0.26, 0.48),
          pathPoints: const [
            Offset(0.68, 0.42),
            Offset(0.68, 0.72),
            Offset(0.50, 0.84),
            Offset(0.30, 0.74),
            Offset(0.26, 0.48),
          ],
          hintText: '② ارسم كأس النون المنحني وصعوداً لليسار ↶',
        ),
        LetterStroke(
          index: 3,
          label: '٣',
          start: const Offset(0.50, 0.30),
          end: const Offset(0.50, 0.30),
          pathPoints: const [Offset(0.50, 0.30)],
          hintText: '③ اضغط لوضع نقطة النون في الأعلى •',
          isTapOnly: true,
        ),
      ];
    }
    // يبدأ (نـ) أو مفصول (ن منفصل): كأس النون ونقطة
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: const Offset(0.72, 0.44),
        end: const Offset(0.26, 0.48),
        pathPoints: const [
          Offset(0.72, 0.44),
          Offset(0.70, 0.76),
          Offset(0.50, 0.84),
          Offset(0.28, 0.74),
          Offset(0.26, 0.48),
        ],
        hintText: '① ارسم كأس النون المستدير وصعوداً ↶',
      ),
      LetterStroke(
        index: 2,
        label: '٢',
        start: const Offset(0.50, 0.30),
        end: const Offset(0.50, 0.30),
        pathPoints: const [Offset(0.50, 0.30)],
        hintText: '② اضغط لوضع نقطة النون في الأعلى •',
        isTapOnly: true,
      ),
    ];
  }

  // ─── مقاطع حرف الهاء (هـ / ه) — مطابقة لـ ه.jpg ───
  static List<LetterStroke> _getHaaEndStrokes(String position) {
    if (position == 'isolated' || position == 'end_disconnected') {
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.50, 0.25),
          end: Offset(0.50, 0.25),
          pathPoints: [
            Offset(0.50, 0.25),
            Offset(0.64, 0.30),
            Offset(0.70, 0.46),
            Offset(0.64, 0.63),
            Offset(0.50, 0.68),
            Offset(0.36, 0.63),
            Offset(0.30, 0.46),
            Offset(0.36, 0.30),
            Offset(0.50, 0.25),
          ],
          hintText: '① ارسم دائرة الهاء المغلقة ⭕',
          strokeWidth: 18.0,
        ),
      ];
    }
    if (position == 'start' || position == 'mid_disconnected') {
      // مطابقة تماماً لصورة Kiwii (ه.jpg) بمسار واحد متّصل صحيح الترتيب:
      // النقطة الصفراء أعلى القبة → نزول مائل لأسفل-اليمين → التفاف داخل الدائرة الداخلية مع عقارب الساعة → انطلاق أفقي لخط النهاية يساراً
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.52, 0.29),
          end: Offset(0.13, 0.72),
          pathPoints: [
            // 1. البداية من النقطة الصفراء ثم النزول المائل لليمين والأسفل
            Offset(0.52, 0.29),
            Offset(0.66, 0.39),
            Offset(0.79, 0.48),
            Offset(0.85, 0.58),
            Offset(0.81, 0.68),
            Offset(0.71, 0.72),
            Offset(0.56, 0.72),
            // 2. الالتفاف صعوداً داخل الدائرة الداخلية (مع عقارب الساعة: يسار ← أعلى ← يمين ← أسفل)
            Offset(0.41, 0.71),
            Offset(0.36, 0.61),
            Offset(0.36, 0.49),
            Offset(0.44, 0.40),
            Offset(0.54, 0.41),
            Offset(0.61, 0.49),
            Offset(0.61, 0.61),
            Offset(0.55, 0.71),
            // 3. الانطلاق أفقياً على السطر إلى خط النهاية يساراً
            Offset(0.42, 0.72),
            Offset(0.27, 0.72),
            Offset(0.13, 0.72),
          ],
          hintText: 'ابدأ من النقطة الصفراء، انزل للأسفل ثم لُفَّ الدائرة الداخلية وانطلق لخط النهاية ⬅️',
          strokeWidth: 18.0,
        ),
      ];
    }
    if (position == 'middle') {
      // الهاء الوسطى (ـهـ) بحلقتين واضحتين مفتوحتين (علوية وسفلية)
      return const [
        LetterStroke(
          index: 1,
          label: '١',
          start: Offset(0.90, 0.54),
          end: Offset(0.12, 0.54),
          pathPoints: [
            Offset(0.90, 0.54),
            Offset(0.66, 0.54),
            Offset(0.63, 0.35),
            Offset(0.55, 0.23),
            Offset(0.45, 0.23),
            Offset(0.37, 0.35),
            Offset(0.40, 0.50),
            Offset(0.50, 0.56),
            Offset(0.60, 0.64),
            Offset(0.61, 0.77),
            Offset(0.52, 0.86),
            Offset(0.41, 0.82),
            Offset(0.37, 0.68),
            Offset(0.36, 0.54),
            Offset(0.12, 0.54),
          ],
          hintText: '① اصعد للحلقة العليا ثم انزل للسفلى وأكمل لليسار ⬅️',
          strokeWidth: 14.5,
        ),
      ];
    }
    // end (connected ـه بعنق واضح ورأس مفتوح)
    return const [
      LetterStroke(
        index: 1,
        label: '١',
        start: Offset(0.88, 0.64),
        end: Offset(0.64, 0.58),
        pathPoints: [
          Offset(0.88, 0.64),
          Offset(0.66, 0.64),
          Offset(0.66, 0.44),
          Offset(0.62, 0.29),
          Offset(0.50, 0.24),
          Offset(0.38, 0.30),
          Offset(0.33, 0.45),
          Offset(0.39, 0.60),
          Offset(0.52, 0.64),
          Offset(0.64, 0.58),
        ],
        hintText: '① اسحب على السطر ثم اصعد وأغلق عنق الهاء المتصلة ↶',
        strokeWidth: 17.0,
      ),
    ];
  }

  // ─── مقاطع حرف الواو (و / ـو) — تصميم نسخي انسيابي متقن برأس دائري متوازن وذيل هلالي رشيق ───
  static List<LetterStroke> _getWaawStrokes(String position) {
    final isConnectedRight = position == 'middle' || position == 'end';
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: isConnectedRight ? const Offset(0.90, 0.48) : const Offset(0.67, 0.49),
        end: const Offset(0.20, 0.80),
        pathPoints: isConnectedRight
            ? const [
                Offset(0.90, 0.48),
                Offset(0.73, 0.48),
                Offset(0.72, 0.33),
                Offset(0.64, 0.22),
                Offset(0.52, 0.22),
                Offset(0.43, 0.32),
                Offset(0.44, 0.44),
                Offset(0.56, 0.51),
                Offset(0.71, 0.49),
                Offset(0.68, 0.64),
                Offset(0.58, 0.77),
                Offset(0.41, 0.85),
                Offset(0.20, 0.80),
              ]
            : const [
                // 1. استدارة رأس الواو الدائري الكامل مع عقارب الساعة (يسار ← أعلى ← يمين)
                Offset(0.67, 0.49),
                Offset(0.53, 0.50),
                Offset(0.43, 0.42),
                Offset(0.43, 0.30),
                Offset(0.52, 0.21),
                Offset(0.65, 0.23),
                Offset(0.73, 0.34),
                Offset(0.73, 0.48),
                // 2. انسياب الذيل الهلالي الرشيق أسفل السطر نحو اليسار
                Offset(0.69, 0.64),
                Offset(0.58, 0.77),
                Offset(0.41, 0.85),
                Offset(0.20, 0.80),
              ],
        hintText: isConnectedRight
            ? 'اسحب خط الاتصال، لُفَّ رأس الواو الدائري ثم انزل بالذيل المقوّس ↙️'
            : 'ابدأ من النقطة الصفراء، لُفَّ رأس الواو الدائري ثم انزل بالذيل المقوّس ↙️',
        strokeWidth: 18.0,
      ),
    ];
  }

  // ─── مقاطع حرف الياء (ي) ───
  static List<LetterStroke> _getYaaStrokes(String position) {
    final isMidOrEnd = position == 'middle' || position == 'end';
    final isJoinedLeft = position == 'start' || position == 'middle' || position == 'mid_disconnected';
    if (isJoinedLeft) {
      if (isMidOrEnd) {
        // ـيـ / ـي: ① ذراع اتصال أيمن، ② سنّة+خط اتصال أيسر (بلا رجوع)، ③④ نقطتان
        return [
          LetterStroke(
            index: 1,
            label: '١',
            start: const Offset(0.88, 0.58),
            end: const Offset(0.68, 0.58),
            pathPoints: const [
              Offset(0.88, 0.58),
              Offset(0.68, 0.58),
            ],
            hintText: '① اسحب خط الاتصال الأيمن ⬅️',
          ),
          LetterStroke(
            index: 2,
            label: '٢',
            start: const Offset(0.68, 0.42),
            end: const Offset(0.20, 0.58),
            pathPoints: const [
              Offset(0.68, 0.42),
              Offset(0.68, 0.58),
              Offset(0.20, 0.58),
            ],
            hintText: '② ارسم سنّة الياء ثم اسحب خط الاتصال لليسار ⬅️',
          ),
          const LetterStroke(
            index: 3,
            label: '٣',
            start: Offset(0.74, 0.77),
            end: Offset(0.74, 0.77),
            pathPoints: [Offset(0.74, 0.77)],
            hintText: '③ اضغط لوضع النقطة الأولى تحت الياء •',
            isTapOnly: true,
          ),
          const LetterStroke(
            index: 4,
            label: '٤',
            start: Offset(0.56, 0.77),
            end: Offset(0.56, 0.77),
            pathPoints: [Offset(0.56, 0.77)],
            hintText: '④ اضغط لوضع النقطة الثانية تحت الياء ••',
            isTapOnly: true,
          ),
        ];
      }
      // يـ (بداية): سنّة مباشرة بلا ذراع اتصال
      return [
        LetterStroke(
          index: 1,
          label: '١',
          start: const Offset(0.68, 0.42),
          end: const Offset(0.20, 0.58),
          pathPoints: const [
            Offset(0.68, 0.42),
            Offset(0.68, 0.58),
            Offset(0.20, 0.58),
          ],
          hintText: '① ارسم سنّة الياء ثم اسحب خط الاتصال لليسار ⬅️',
        ),
        const LetterStroke(
          index: 2,
          label: '٢',
          start: Offset(0.74, 0.77),
          end: Offset(0.74, 0.77),
          pathPoints: [Offset(0.74, 0.77)],
          hintText: '② اضغط لوضع النقطة الأولى تحت الياء •',
          isTapOnly: true,
        ),
        const LetterStroke(
          index: 3,
          label: '٣',
          start: Offset(0.56, 0.77),
          end: Offset(0.56, 0.77),
          pathPoints: [Offset(0.56, 0.77)],
          hintText: '③ اضغط لوضع النقطة الثانية تحت الياء ••',
          isTapOnly: true,
        ),
      ];
    }
    return [
      LetterStroke(
        index: 1,
        label: '١',
        start: isMidOrEnd ? const Offset(0.88, 0.48) : const Offset(0.74, 0.36),
        end: const Offset(0.20, 0.46),
        pathPoints: [
          if (isMidOrEnd) const Offset(0.88, 0.48),
          const Offset(0.74, 0.36),
          const Offset(0.58, 0.30),
          const Offset(0.48, 0.40),
          const Offset(0.66, 0.52),
          const Offset(0.60, 0.70),
          const Offset(0.42, 0.75),
          const Offset(0.24, 0.66),
          const Offset(0.20, 0.46),
        ],
        hintText: '① انحني برأس الياء ثم ارسم الكأس الكبير وصعوداً لليسار ↶',
        strokeWidth: 18.0,
      ),
      const LetterStroke(
        index: 2,
        label: '٢',
        start: Offset(0.56, 0.90),
        end: Offset(0.56, 0.90),
        pathPoints: [Offset(0.56, 0.90)],
        hintText: '② اضغط لوضع النقطة الأولى تحت الياء •',
        isTapOnly: true,
      ),
      const LetterStroke(
        index: 3,
        label: '٣',
        start: Offset(0.38, 0.90),
        end: Offset(0.38, 0.90),
        pathPoints: [Offset(0.38, 0.90)],
        hintText: '③ اضغط لوضع النقطة الثانية تحت الياء ••',
        isTapOnly: true,
      ),
    ];
  }
}
