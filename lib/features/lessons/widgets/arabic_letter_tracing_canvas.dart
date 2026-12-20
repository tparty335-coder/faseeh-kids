import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'tracing_stroke_data.dart';
import 'tracing_canvas_painter.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
export 'tracing_stroke_data.dart';
export 'tracing_canvas_painter.dart';
part 'arabic_letter_tracing_gestures.dart';

/// يحجز حلبة اللمس فوراً للوحة التتبع عند اللمس داخلها حتى لا يسرق SingleChildScrollView
/// السحبات الرأسية الصاعدة أو الهابطة (مثل عصا الألف المتصلة ـأ واللام والكاف) على الهواتف.
class _EagerCanvasArenaRecognizer extends OneSequenceGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    startTrackingPointer(event.pointer, event.transform);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  String get debugDescription => 'eager_tracing_canvas_lock';

  @override
  void didStopTrackingLastPointer(int pointer) {}
}

/// لوحة تتبع وكتابة الحرف العربي بأسلوب لينغو بنانا التفاعلي
class ArabicLetterTracingCanvas extends StatefulWidget {
  final String letterChar;
  final String position; // 'isolated', 'start', 'middle', 'end'
  final String exampleWord;
  final String exampleEmoji;
  final VoidCallback? onComplete;
  final Color primaryColor;
  final bool compactChrome;

  const ArabicLetterTracingCanvas({
    super.key,
    required this.letterChar,
    this.position = 'isolated',
    this.exampleWord = 'أَسَد',
    this.exampleEmoji = '🦁',
    this.onComplete,
    this.primaryColor = AppSemanticColors.redAccent,
    this.compactChrome = false,
  });


  @override
  State<ArabicLetterTracingCanvas> createState() =>
      _ArabicLetterTracingCanvasState();
}

class _ArabicLetterTracingCanvasState extends State<ArabicLetterTracingCanvas>
    with SingleTickerProviderStateMixin {
  void _applyState(VoidCallback fn) => setState(fn);
  late List<LetterStroke> _strokes;
  int _currentStrokeIndex = 0;
  final List<List<Offset>> _completedStrokePaths = [];
  final List<Offset> _currentDrawingPoints = [];
  final Set<int> _coveredGuideIndices = {};
  int _highestReachedPointIndex = 0;
  int _mistakeCount = 0;
  int _earnedStars = 0;
  bool _isDrawing = false;
  bool _isWrongStartShake = false;
  bool _isAllCompleted = false;
  int? _activePointerId;
  bool _canChainFromSamePointer = false;
  bool _strokeStartedByChain = false;
  double _currentDragDistance = 0.0;
  Offset? _lastPointerPos;

  late AnimationController _pulseController;

  String get _starsStorageKey => 'trace_stars_${widget.letterChar}_${widget.position}';

  static String _letterBadge(String letter) {
    const letters = [
      'أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص',
      'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'هـ', 'و', 'ي'
    ];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final normalizedLetter = letter == 'ه' ? 'هـ' : letter;
    final idx = letters.indexOf(normalizedLetter);
    final num = idx >= 0 ? idx + 1 : 1;
    final arabicNum = num.toString().split('').map((d) => arabicDigits[int.parse(d)]).join();
    return '$arabicNum / ٢٨';
  }

  void _loadSavedStars() {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final box = Hive.box(AppConstants.lessonProgressBox);
        _earnedStars = (box.get(_starsStorageKey, defaultValue: 0) as int?) ?? 0;
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'tracing_canvas');
    }
  }

  void _saveStars(int stars) {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final box = Hive.box(AppConstants.lessonProgressBox);
        final prev = (box.get(_starsStorageKey, defaultValue: 0) as int?) ?? 0;
        if (stars > prev) {
          box.put(_starsStorageKey, stars);
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'tracing_canvas');
    }
  }

  @override
  void initState() {
    super.initState();
    _strokes = ArabicLetterTracingData.getStrokesForLetter(
      widget.letterChar,
      position: widget.position,
    );
    _loadSavedStars();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ArabicLetterTracingCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letterChar != widget.letterChar ||
        oldWidget.position != widget.position) {
      setState(() {
        _strokes = ArabicLetterTracingData.getStrokesForLetter(
          widget.letterChar,
          position: widget.position,
        );
        _resetCanvas();
        _loadSavedStars();
      });
    }
  }

  @override
  void dispose() {
    try {
      AudioService.instance.stop();
    } catch (_) {
      // Best-effort audio stop during navigation/dispose.
    }
    _pulseController.dispose();
    super.dispose();
  }

  void _resetCanvas() {
    setState(() {
      _currentStrokeIndex = 0;
      _completedStrokePaths.clear();
      _currentDrawingPoints.clear();
      _coveredGuideIndices.clear();
      _highestReachedPointIndex = 0;
      _mistakeCount = 0;
      _isDrawing = false;
      _isWrongStartShake = false;
      _isAllCompleted = false;
      _activePointerId = null;
      _canChainFromSamePointer = false;
      _strokeStartedByChain = false;
      _currentDragDistance = 0.0;
      _lastPointerPos = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stroke = _currentStrokeIndex < _strokes.length
        ? _strokes[_currentStrokeIndex]
        : null;

    final currentHint = _isAllCompleted
        ? 'مُمْتَازٌ! كَتَبْتَ حَرْفَ (${widget.letterChar}) بِنَجَاحٍ! (${'⭐' * _earnedStars}) 🎉'
        : (stroke?.hintText ?? '');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.compactChrome) ...[
            // ─── 1. شريط الكبسولة العلوي (عند الاستخدام المنفرد) ───
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
              decoration: BoxDecoration(
                color: widget.primaryColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: widget.primaryColor.withValues(alpha: 0.35), width: 1.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.primaryColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _letterBadge(widget.letterChar),
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${widget.exampleEmoji} ${widget.exampleWord}',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: widget.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  if (_earnedStars > 0) ...[
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        return Icon(
                          i < _earnedStars ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: AppSemanticColors.goldWarm,
                          size: 20,
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ─── 2. لوحة التتبع الفيكتورية البيضاء (أسلوب Kiwii / Montessori) ───
          LayoutBuilder(
            builder: (context, outerConstraints) {
              final maxW = outerConstraints.maxWidth.isFinite
                  ? outerConstraints.maxWidth
                  : 360.0;
              final screenWidth = MediaQuery.sizeOf(context).width;
              final isTablet = screenWidth > 600;
              final canvasWidth = widget.compactChrome
                  ? maxW.clamp(240.0, 440.0)
                  : (isTablet
                      ? (screenWidth * 0.50).clamp(320.0, 480.0)
                      : math.min(340.0, maxW));
              final canvasHeight = canvasWidth * (340.0 / 320.0);

              return Center(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: canvasWidth,
                      height: canvasHeight,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _isWrongStartShake
                              ? Colors.redAccent
                              : (_isAllCompleted
                                  ? AppSemanticColors.emeraldBright
                                  : (widget.compactChrome
                                      ? widget.primaryColor.withValues(alpha: 0.14)
                                      : widget.primaryColor.withValues(alpha: 0.28))),
                          width: _isWrongStartShake || _isAllCompleted
                              ? 2.8
                              : (widget.compactChrome ? 1.2 : 2.0),
                        ),
                        boxShadow: widget.compactChrome && !_isWrongStartShake
                            ? null
                            : [
                                BoxShadow(
                                  color: _isWrongStartShake
                                      ? Colors.redAccent.withValues(alpha: 0.25)
                                      : widget.primaryColor.withValues(alpha: 0.10),
                                  blurRadius: 18,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                      ),
                      child: child,
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = Size(constraints.maxWidth, constraints.maxHeight);

                        return RawGestureDetector(
                          behavior: HitTestBehavior.opaque,
                          gestures: {
                            _EagerCanvasArenaRecognizer:
                                GestureRecognizerFactoryWithHandlers<_EagerCanvasArenaRecognizer>(
                              () => _EagerCanvasArenaRecognizer(),
                              (_) {},
                            ),
                          },
                          child: Listener(
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (event) => _onCanvasPointerDown(event, size),
                            onPointerMove: (event) => _onCanvasPointerMove(event, size),
                            onPointerUp: (event) => _onCanvasPointerUp(event, size),
                            onPointerCancel: _onCanvasPointerCancel,
                            child: AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) => CustomPaint(
                                size: size,
                                painter: ArabicLetterTracingPainter(
                                  strokes: _strokes,
                                  currentStrokeIndex: _currentStrokeIndex,
                                  completedStrokePaths: _completedStrokePaths,
                                  currentDrawingPoints: _currentDrawingPoints,
                                  pulseValue: _pulseController.value,
                                  isAllCompleted: _isAllCompleted,
                                  outlineColor: widget.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // ─── 3. شريط التوجيه التفاعلي + النجوم + زر إعادة الكتابة ───
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _isAllCompleted
                      ? AppSemanticColors.emeraldBright.withValues(alpha: 0.12)
                      : (_isWrongStartShake
                          ? Colors.red.withValues(alpha: 0.12)
                          : widget.primaryColor.withValues(alpha: 0.08)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isAllCompleted
                        ? AppSemanticColors.emeraldBright
                        : (_isWrongStartShake
                            ? Colors.red
                            : widget.primaryColor.withValues(alpha: 0.28)),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isAllCompleted
                          ? Icons.check_circle_rounded
                          : (_isWrongStartShake
                              ? Icons.warning_amber_rounded
                              : Icons.touch_app_rounded),
                      color: _isAllCompleted
                          ? AppSemanticColors.emeraldBright
                          : (_isWrongStartShake ? Colors.red : widget.primaryColor),
                      size: 20,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        currentHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: _isAllCompleted
                              ? AppSemanticColors.greenDeep
                              : (_isWrongStartShake ? Colors.red.shade700 : AppSemanticColors.navyInk),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_completedStrokePaths.isNotEmpty || _isAllCompleted)
                OutlinedButton.icon(
                  onPressed: _resetCanvas,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text(
                    'إِعَادَةٌ',
                    style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: widget.primaryColor,
                    side: BorderSide(color: widget.primaryColor.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
