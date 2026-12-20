import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/sequence_widgets/long_vowels_sequence_widget.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/widgets/universal_madd_widgets.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'universal_madd_intro_view.dart';
part 'universal_madd_showcase_view.dart';

/// محطة المدود التفاعلية الحديثة — بتصميم مونتيسوري نظيف وموحّد
/// - شرح تفاعلي لمفهوم المد وحروفه الثلاثة (ا، و، ي) مع صوت الاستوديو الكامل بلا انقطاع
/// - مقارنة صوتية وبصرية مباشرة بين الحركة القصيرة (سَ / سُ / سِ) والمد الطويل (سَا / سُو / سِي)
/// - عرض أمثلة مصوّرة نقية مع تلوين مقطع المد داخل الكلمة (تِمْسَاح، نُسُور، بِرْسِيم...)
class UniversalMaddStation extends StatelessWidget {
  final MaddSpec spec;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const UniversalMaddStation({
    super.key,
    required this.spec,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    if (!spec.useManifestMadd) {
      return LongVowelsSequenceWidget(
        onNext: onNext,
        onPrevious: onPrevious,
        letterChar: spec.letterChar,
      );
    }
    return _ManifestMaddView(
      spec: spec,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}

class _ManifestMaddView extends StatefulWidget {
  final MaddSpec spec;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const _ManifestMaddView({
    required this.spec,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<_ManifestMaddView> createState() => _ManifestMaddViewState();
}

class _ManifestMaddViewState extends State<_ManifestMaddView> {
  int _selected = 0; // 0 = شرح المد، 1..N = أمثلة المدود (ألف، واو، ياء)
  int _token = 0;
  String? _playingTag;
  Timer? _indicatorTimer;
  final Set<int> _visitedTabs = {0};

  static const Color _navy = AppSemanticColors.navyInk;
  static const Color _introColor = Color(0xFF6D28D9);
  static const String _maddDefAudio = 'audio/lessons/baa/sounds/baa_madd_def.mp3';
  static const String _maddTypesAudio = 'audio/lessons/taa/madd/taa_madd_types.mp3';

  static const List<String> _maddShortLabels = ['بِالْأَلِفِ', 'بِالْوَاوِ', 'بِالْيَاءِ'];
  static const List<String> _maddFullNames = [
    'مَدٌّ بِالْأَلِفِ (ا)',
    'مَدٌّ بِالْوَاوِ (و)',
    'مَدٌّ بِالْيَاءِ (ي)',
  ];
  static const List<String> _maddLetters = ['ا', 'و', 'ي'];
  static const List<String> _maddShortVowels = ['َ', 'ُ', 'ِ'];
  static const List<String> _maddShortVowelNames = ['فَتْحَةٌ', 'ضَمَّةٌ', 'كَسْرَةٌ'];
  static const List<String> _maddShortAudioSuffix = ['fatha', 'damma', 'kasra'];
  static const List<Color> _maddColors = [
    AppSemanticColors.redSolid,
    AppSemanticColors.royalBlue,
    AppSemanticColors.emeraldDeep,
  ];

  static const Map<String, String> _shortAudioKey = {
    'أ': 'alif',
    'ب': 'baa',
    'ت': 'taa',
    'ث': 'thaa',
    'ج': 'jeem',
    'ح': 'haa_h',
    'خ': 'khaa',
    'د': 'daal',
    'ذ': 'dhaal',
    'ر': 'raa',
    'ز': 'zaay',
    'س': 'seen',
    'ش': 'sheen',
    'ص': 'saad',
    'ض': 'daad',
    'ط': 'taa_t',
    'ظ': 'dhaa_dh',
    'ع': 'ain',
    'غ': 'ghain',
    'ف': 'faa',
    'ق': 'qaaf',
    'ك': 'kaaf',
    'ل': 'laam',
    'م': 'meem',
    'ن': 'noon',
    'ه': 'haa',
    'هـ': 'haa',
    'و': 'waaw',
    'ي': 'yaa',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playIntro();
    });
  }

  @override
  void dispose() {
    _indicatorTimer?.cancel();
    _token++;
    AudioService.instance.stop();
    super.dispose();
  }

  String _shortVowelDisplay(int maddIndex) {
    final ch = widget.spec.letterChar;
    final norm = ch == 'هـ' ? 'ه' : ch;
    if (norm == 'أ') {
      return const ['أَ', 'أُ', 'إِ'][maddIndex % 3];
    }
    if (norm == 'ه') {
      return const ['هَـ', 'هُـ', 'هِـ'][maddIndex % 3];
    }
    return '$norm${_maddShortVowels[maddIndex % 3]}';
  }

  String _shortVowelAudioPath(int maddIndex) {
    final key = _shortAudioKey[widget.spec.letterChar] ?? 'seen';
    final suffix = _maddShortAudioSuffix[maddIndex % 3];
    return 'audio/letters/short_vowels/${key}_$suffix.mp3';
  }

  void _setPlaying(String tag, Duration duration) {
    _indicatorTimer?.cancel();
    if (mounted) setState(() => _playingTag = tag);
    _indicatorTimer = Timer(duration, () {
      if (mounted && _playingTag == tag) {
        setState(() => _playingTag = null);
      }
    });
  }

  Future<void> _play(String path, {String tag = 'clip'}) async {
    final tk = ++_token;
    final dur = AudioService.instance.getAssetDuration(path);
    _setPlaying(tag, dur + const Duration(milliseconds: 2500));
    try {
      await AudioService.instance.playExclusiveAndWait(
        path,
        channel: AudioChannel.voice,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'universal_madd_audio');
    }
    if (mounted && tk == _token && _playingTag == tag) {
      _indicatorTimer?.cancel();
      setState(() => _playingTag = null);
    }
  }

  /// يشغّل التعريف الصوتي الكامل للمد ثم يليه تعداد أنواعه الثلاثة تسلسلياً بلا أي تقطيع أو تداخل
  Future<void> _playIntro() async {
    final tk = ++_token;
    final defDur = AudioService.instance.getAssetDuration(_maddDefAudio);
    final typesDur = AudioService.instance.getAssetDuration(_maddTypesAudio);
    _setPlaying('intro', defDur + typesDur + const Duration(milliseconds: 3000));
    try {
      await AudioService.instance.playSequenceAndWait(
        const [
          AudioClipSpec(_maddDefAudio),
          AudioClipSpec(_maddTypesAudio),
        ],
        interruptCurrent: true,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'universal_madd_audio');
    }
    if (mounted && tk == _token && _playingTag == 'intro') {
      _indicatorTimer?.cancel();
      setState(() => _playingTag = null);
    }
  }

  void _selectTab(int tabIndex) {
    HapticFeedback.selectionClick();
    setState(() {
      _selected = tabIndex;
      _visitedTabs.add(tabIndex);
    });
    if (tabIndex == 0) {
      _playIntro();
    } else if (tabIndex - 1 < widget.spec.items.length) {
      final item = widget.spec.items[tabIndex - 1];
      _play(item.audioPath, tag: 'madd_${tabIndex - 1}');
    }
  }

  void _goNextStep() {
    final totalTabs = widget.spec.items.length + 1;
    if (_selected < totalTabs - 1) {
      _selectTab(_selected + 1);
    } else {
      _token++;
      AudioService.instance.stop();
      widget.onNext();
    }
  }

  void _goPreviousStep() {
    if (_selected > 0) {
      _selectTab(_selected - 1);
    } else {
      _token++;
      AudioService.instance.stop();
      widget.onPrevious();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.spec.items;
    final showIntro = _selected == 0 || items.isEmpty;
    final activeAccent = showIntro
        ? _introColor
        : (items[_selected - 1].accentColor ?? _maddColors[(_selected - 1) % _maddColors.length]);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: AppSemanticColors.slateSurface,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 600;
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 20 : 12,
                      vertical: 12,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: Column(
                          children: [
                            // ── 1. شريط التبويبات الـ 4 الموحّد ──
                            _buildTopTabs(items),
                            const SizedBox(height: 14),

                            // ── 2. المحتوى التفاعلي (شرح المد أو مثال المد المختار) ──
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              child: showIntro
                                  ? _buildIntroView(items, isWide)
                                  : _buildItemShowcase(
                                      items[_selected - 1],
                                      _selected - 1,
                                      isWide,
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

            // ── 3. شريط التنقل السفلي الموحّد المقاوم لأي overflow ──
            _buildBottomBar(items.length + 1, activeAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildTopTabs(List<MaddItem> items) {
    final total = items.length + 1;
    return Row(
      children: List.generate(total, (i) {
        final isIntro = i == 0;
        final col = isIntro
            ? _introColor
            : (items[i - 1].accentColor ?? _maddColors[(i - 1) % _maddColors.length]);
        final isSelected = _selected == i;
        final isVisited = _visitedTabs.contains(i);
        final topText = isIntro ? '📖' : items[i - 1].displayChar;
        final subText = isIntro
            ? 'مَا هُوَ الْمَدُّ؟'
            : _maddShortLabels[(i - 1) % _maddShortLabels.length];

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == total - 1 ? 0 : 6),
            child: Material(
              color: isSelected
                  ? col
                  : (isVisited ? col.withValues(alpha: 0.06) : Colors.white),
              borderRadius: BorderRadius.circular(18),
              elevation: isSelected ? 3 : 0,
              shadowColor: col.withValues(alpha: 0.35),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _selectTab(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected ? col : col.withValues(alpha: 0.25),
                      width: isSelected ? 2.0 : 1.4,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              topText,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: isIntro ? 18 : 22,
                                fontWeight: FontWeight.w900,
                                color: isSelected ? Colors.white : col,
                                height: 1.05,
                              ),
                            ),
                            if (isVisited && !isSelected && !isIntro) ...[
                              const SizedBox(width: 3),
                              Icon(Icons.check_circle_rounded, size: 13, color: col),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          subText,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.96)
                                : AppSemanticColors.slateMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

}
