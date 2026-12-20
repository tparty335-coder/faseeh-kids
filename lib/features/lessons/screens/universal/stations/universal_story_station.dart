import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'universal_story_overlays.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// محطة قصة الحرف — عامة ومدفوعة بالبيانات (StorySpec)
/// مطابقة لتصميم محطة قصة حرف الباء (إطار مصور واضح + شريط عنوان + تنقل سلس)
/// ═══════════════════════════════════════════════════════════════════════
class UniversalStoryStation extends StatefulWidget {
  final StorySpec spec;
  final String letter;
  final Color accentColor;
  final String mascotEmoji;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const UniversalStoryStation({
    super.key,
    required this.spec,
    required this.letter,
    required this.accentColor,
    required this.mascotEmoji,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<UniversalStoryStation> createState() => _UniversalStoryStationState();
}

class _UniversalStoryStationState extends State<UniversalStoryStation> {
  void _applyState(VoidCallback fn) => setState(fn);
  final PageController _pageController = PageController();
  int _currentSceneIndex = 0;
  bool _isPlayingAudio = false;
  int _audioToken = 0;
  bool _interactionCompleted = false;
  int? _selectedChoiceIndex;
  final Set<String> _foundTargets = {};
  String? _wrongFeedbackLabel;
  late final ConfettiController _confettiController;

  List<StoryScene> get _scenes => widget.spec.scenes;

  static const List<String> _sceneTitles = [
    'المشهد الأول',
    'المشهد الثاني',
    'المشهد الثالث',
    'المشهد الرابع',
    'المشهد الخامس',
    'المشهد السادس',
    'نشيد الحرف 🎵',
    'المشهد الثامن',
  ];

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _playSceneAudio(0));
  }

  @override
  void dispose() {
    _audioToken++;
    _confettiController.dispose();
    _pageController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  Future<void> _playSceneAudio(int sceneIndex) async {
    if (!mounted || sceneIndex >= _scenes.length) return;
    final tk = ++_audioToken;
    setState(() {
      _isPlayingAudio = true;
      _interactionCompleted = false;
    });
    try {
      await AudioService.instance.playExclusiveAndWait(
        _scenes[sceneIndex].audioPath,
        maxWaitMs: 60000,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'story_scene_audio');
    }
    if (mounted && tk == _audioToken) {
      setState(() => _isPlayingAudio = false);
    }
  }

  void _goToScene(int index) {
    if (index < 0 || index >= _scenes.length) return;
    setState(() {
      _currentSceneIndex = index;
      _interactionCompleted = false;
      _selectedChoiceIndex = null;
      _foundTargets.clear();
      _wrongFeedbackLabel = null;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    _playSceneAudio(index);
  }

  Future<void> _onTargetTapped(
      StoryTargetItem target, WordFindStoryInteraction wf) async {
    final tk = ++_audioToken;
    if (target.isCorrect) {
      if (_foundTargets.contains(target.label)) return;
      final newFound = _foundTargets.length + 1;
      final correctCount = wf.targets.where((t) => t.isCorrect).length;
      final allDone = newFound >= correctCount;
      setState(() {
        _foundTargets.add(target.label);
        _wrongFeedbackLabel = null;
        if (allDone) _interactionCompleted = true;
      });
      if (allDone) {
        _confettiController.play();
      }
      try {
        if (allDone) {
          await AudioService.instance.playSequenceAndWait(
            [
              if (target.wordAudioPath != null && target.wordAudioPath!.isNotEmpty)
                AudioClipSpec(
                  target.wordAudioPath!,
                  pauseAfter: const Duration(milliseconds: 220),
                ),
              AudioClipSpec(wf.correctAudioPath),
            ],
            interruptCurrent: true,
          );
        } else {
          final clip = (target.wordAudioPath != null && target.wordAudioPath!.isNotEmpty)
              ? target.wordAudioPath!
              : wf.correctAudioPath;
          await AudioService.instance.playExclusiveAndWait(clip);
        }
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'story_target_correct');
      }
      if (!mounted || tk != _audioToken) return;
    } else {
      setState(() => _wrongFeedbackLabel = target.label);
      try {
        await AudioService.instance.playExclusive(wf.wrongAudioPath);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'story_target_wrong');
      }
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && _wrongFeedbackLabel == target.label) {
          setState(() => _wrongFeedbackLabel = null);
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final scene = _scenes[_currentSceneIndex];
    final screenSize = MediaQuery.of(context).size;
    final isLastScene = _currentSceneIndex == _scenes.length - 1;
    final sceneTitle = scene.isNasheed
        ? 'نشيد حرف (${widget.letter}) 🎵'
        : (_currentSceneIndex < _sceneTitles.length
            ? '${_sceneTitles[_currentSceneIndex]} — قِصَّةُ حَرْفِ (${widget.letter})'
            : 'مَشْهَدُ (${_currentSceneIndex + 1})');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          // ── خلفية طبيعية هادئة ──────────────────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFDE7),
                    Color(0xFFF1F8E9),
                    AppSemanticColors.mintTint,
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              // ── 1. الشريط العلوي للمشهد ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // شارة عنوان المشهد
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6D4C41),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_stories_rounded, color: Colors.amber, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                sceneTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // نقاط المشاهد
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_scenes.length, (i) {
                        final isActive = i == _currentSceneIndex;
                        return GestureDetector(
                          onTap: () => _goToScene(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 22 : 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? widget.accentColor
                                  : Colors.brown.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(width: 8),

                    // زر إعادة الصوت
                    GestureDetector(
                      onTap: () => _playSceneAudio(_currentSceneIndex),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isPlayingAudio ? Colors.orange.shade700 : widget.accentColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isPlayingAudio
                                  ? Icons.volume_up_rounded
                                  : Icons.replay_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_currentSceneIndex + 1}/${_scenes.length}',
                              style: const TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── 2. إطار المشهد المصور الأصلي بنسبة أبعاده الطبيعية دون مطّ أو قصّ ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: scene.aspectRatio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFF795548), width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: PageView.builder(
                            controller: _pageController,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _scenes.length,
                            itemBuilder: (_, i) {
                              final sc = _scenes[i];
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  FaseehAssetImage(
                                    sc.imagePath,
                                    fit: BoxFit.fill,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(
                                        widget.mascotEmoji,
                                        style: const TextStyle(fontSize: 72),
                                      ),
                                    ),
                                  ),
                                  if (sc.interaction is WordFindStoryInteraction)
                                    _buildWordFindOverlay(
                                        sc.interaction as WordFindStoryInteraction),
                                  if (sc.interaction is HotspotInteraction)
                                    _buildSceneHotspotOverlay(
                                        sc.interaction as HotspotInteraction),
                                  if (sc.interaction is MultipleChoiceInteraction)
                                    _buildSceneMultipleChoiceHotspots(
                                        sc.interaction as MultipleChoiceInteraction),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── 2.5 بطاقة الاختيار المتعدد أو بطاقة النص المشكول ──────────
              if (scene.interaction is MultipleChoiceInteraction)
                _buildMultipleChoiceCard(
                  scene.interaction as MultipleChoiceInteraction,
                  screenSize,
                )
              else if (scene.captionText != null && scene.captionText!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 880),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.accentColor.withValues(alpha: 0.6),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      scene.captionText!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: screenSize.width > 600 ? 17 : 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3E2723),
                        height: 1.4,
                      ),
                    ),
                  ),
                ),

              // ── 3. شريط أزرار التنقل السفلي ──────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _previousScene,
                        icon: const Icon(Icons.arrow_back_rounded, size: 19),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _currentSceneIndex == 0 ? 'الأهداف' : 'المشهد السابق',
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _nextScene,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLastScene
                              ? AppSemanticColors.forestGreen
                              : widget.accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 5,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isLastScene
                                    ? 'إِنْهَاءُ الْقِصَّةِ'
                                    : 'الْمَشْهَدُ التَّالِي',
                                style: const TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                isLastScene
                                    ? Icons.check_circle_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── كونفيتي للتفاعل ───────────────────────────────────────────
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green, Colors.blue, Colors.yellow, Colors.orange
              ],
            ),
          ),
        ],
      ),
    );
  }
}
