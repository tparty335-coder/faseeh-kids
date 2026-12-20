import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/features/lessons/data/letter_tracing_words_catalog.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/lessons/widgets/arabic_letter_tracing_canvas.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/widgets/cropped_white_illustration.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'unified_kiwii_writing_views.dart';

/// محطة كتابة وتتبّع الحرف الموحّدة لجميع الحروف الـ 28 بأسلوب Kiwii / Montessori
/// - بطاقة بيضاء ناصعة مع حرف مفرّغ بإطار ملون وخطوط متقطعة وأسهم توجيهية ونقطة بداية ذهبية
/// - 4 مواضع تفاعلية كاملة (منفصل / أول / وسط / آخر الكلمة) مع نطق صوتي لكل موضع
/// - 4 كلمات مصوّرة ناطقة على خلفية بيضاء ناصعة تحيط بالحرف (مثل ا.jpg و م.jpg)
class UnifiedKiwiiWritingStation extends StatefulWidget {
  final String letterChar;
  final TracingSpec? tracingSpec;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const UnifiedKiwiiWritingStation({
    super.key,
    required this.letterChar,
    this.tracingSpec,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<UnifiedKiwiiWritingStation> createState() => _UnifiedKiwiiWritingStationState();
}

class _UnifiedKiwiiWritingStationState extends State<UnifiedKiwiiWritingStation> {
  static const Color _navyTitle = AppSemanticColors.navyInk;

  late TracingLetterProfile _profile;
  int _selectedPosIndex = 0;
  bool _useAltVariant = false;
  int _audioToken = 0;
  int? _activeWordIndex;
  final Set<String> _completedPositions = {};

  int _defaultPosIndexFor(String letterChar) => letterChar == 'ه' ? 1 : 0;

  String _activePositionCode(TracingPositionItem pos) {
    if (_useAltVariant && pos.altPosition != null) return pos.altPosition!;
    return pos.position;
  }

  String _activeExampleWord(TracingPositionItem pos) {
    if (_useAltVariant && pos.altExampleWord != null) return pos.altExampleWord!;
    return pos.exampleWord;
  }

  @override
  void initState() {
    super.initState();
    _profile = LetterTracingWordsCatalog.getProfile(
      widget.letterChar,
      tracingSpec: widget.tracingSpec,
    );
    _selectedPosIndex = _defaultPosIndexFor(_profile.letterChar);
    _useAltVariant = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playAudio(_profile.introAudioPath);
    });
  }

  @override
  void didUpdateWidget(covariant UnifiedKiwiiWritingStation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letterChar != widget.letterChar ||
        oldWidget.tracingSpec != widget.tracingSpec) {
      setState(() {
        _profile = LetterTracingWordsCatalog.getProfile(
          widget.letterChar,
          tracingSpec: widget.tracingSpec,
        );
        _selectedPosIndex = _defaultPosIndexFor(_profile.letterChar);
        _useAltVariant = false;
        _activeWordIndex = null;
        _completedPositions.clear();
      });
    }
  }

  @override
  void dispose() {
    _audioToken++;
    AudioService.instance.stop();
    super.dispose();
  }

  Future<void> _playAudio(String path) async {
    if (path.isEmpty) return;
    final tk = ++_audioToken;
    try {
      await AudioService.instance.playExclusive(path, channel: AudioChannel.voice);
      if (!mounted || tk != _audioToken) return;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'kiwii_writing_audio');
    }
  }

  void _onSelectPosition(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPosIndex = index;
      _useAltVariant = false;
    });
    _playAudio(_profile.positions[index].audioPath);
  }

  void _onSelectVariant(bool useAlt) {
    HapticFeedback.selectionClick();
    setState(() => _useAltVariant = useAlt);
  }

  void _onTapWord(int idx, TracingWordIllustration item) {
    HapticFeedback.lightImpact();
    setState(() => _activeWordIndex = idx);
    _playAudio(item.audioPath);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted && _activeWordIndex == idx) {
        setState(() => _activeWordIndex = null);
      }
    });
  }

  void _onPositionCompleted(String posCode) {
    if (!mounted) return;
    setState(() => _completedPositions.add(posCode));
  }

  @override
  Widget build(BuildContext context) {
    final pos = _profile.positions[_selectedPosIndex];
    final accent = _profile.accentColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: AppSemanticColors.slateSurface,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 18 : 12,
                      vertical: 10,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: Column(
                          children: [
                            // ── 1. شريط مواضع الحرف الـ 4 (منفصل / أول / وسط / آخر) ──
                            _buildPositionTabs(accent),
                            const SizedBox(height: 12),

                            // ── 2. بطاقة Kiwii البيضاء الناصعة (العنوان + المضمار + الكلمات الـ 4) ──
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: isWide ? 20 : 12,
                                vertical: isWide ? 18 : 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.24),
                                  width: 2.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppSemanticColors.slateTitle.withValues(alpha: 0.06),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // عنوان Kiwii الكحلي الداكن (مثل: حرف الألف / حرف الباء / حرف الميم)
                                  _buildWorksheetHeader(accent, pos),
                                  if (pos.hasDualVariant) ...[
                                    const SizedBox(height: 10),
                                    _buildDualVariantSwitcher(pos, accent),
                                  ],
                                  const SizedBox(height: 12),

                                  // التخطيط المتجاوب: تابلت (كلمات يمين + الحرف بالمنتصف + كلمات يسار)
                                  // أو هاتف (الحرف بالكامل فوق + شبكة الكلمات الـ 4 تحته)
                                  if (isWide)
                                    _buildWideWorksheetBody(pos, accent)
                                  else
                                    _buildCompactWorksheetBody(pos, accent),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── 3. شريط التنقل السفلي الموحّد ──
            _buildBottomBar(accent),
          ],
        ),
      ),
    );
  }

  Widget _buildWorksheetHeader(Color accent, TracingPositionItem pos) {
    return Row(
      children: [
        // زر إعادة سماع صوت الموضع الحالي
        Tooltip(
          message: pos.shortLabel,
          child: Material(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _playAudio(pos.audioPath),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Icon(Icons.volume_up_rounded, color: accent, size: 22),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _profile.definiteTitle,
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _navyTitle,
                  height: 1.15,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // زر شرح الكتابة
        Tooltip(
          message: 'شرح الكتابة',
          child: Material(
            color: AppSemanticColors.slateChipBg,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _playAudio(_profile.introAudioPath),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Icon(Icons.record_voice_over_rounded, color: _navyTitle, size: 21),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// شريط اختيار شكلي الحرف (متصل بما قبله / منفصل عما قبله) في وسط وآخر الكلمة
  Widget _buildDualVariantSwitcher(TracingPositionItem pos, Color accent) {
    final isEnd = pos.position == 'end';
    final primaryDone = _completedPositions.contains(pos.position);
    final altDone = pos.altPosition != null && _completedPositions.contains(pos.altPosition);

    Widget buildChip({
      required bool selected,
      required bool done,
      required String glyph,
      required String label,
      required String? word,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Material(
          color: selected
              ? accent.withValues(alpha: 0.13)
              : (done ? AppSemanticColors.emeraldTint : AppSemanticColors.slateSurface),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? accent
                      : (done ? AppSemanticColors.emeraldAccent : AppSemanticColors.slateDivider),
                  width: selected ? 2.0 : 1.2,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: selected ? accent : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? accent : AppSemanticColors.slateBorder,
                        ),
                      ),
                      child: Text(
                        glyph,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: selected ? Colors.white : _navyTitle,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      isEnd && word != null && word.isNotEmpty
                          ? '$label • $word'
                          : label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? accent : AppSemanticColors.slateBody,
                      ),
                    ),
                    if (done) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppSemanticColors.emeraldAccent,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Row(
        children: [
          buildChip(
            selected: !_useAltVariant,
            done: primaryDone,
            glyph: pos.displayForm,
            label: pos.primaryVariantLabel ?? 'مُتَّصِلٌ',
            word: pos.exampleWord,
            onTap: () => _onSelectVariant(false),
          ),
          const SizedBox(width: 8),
          buildChip(
            selected: _useAltVariant,
            done: altDone,
            glyph: pos.altDisplayForm ?? pos.displayForm,
            label: pos.altVariantLabel ?? 'مُنْفَصِلٌ',
            word: pos.altExampleWord,
            onTap: () => _onSelectVariant(true),
          ),
        ],
      ),
    );
  }
}
