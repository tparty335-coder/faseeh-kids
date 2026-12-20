import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';
import 'package:faseeh_kids/features/assessment/widgets/cropped_illustration_box.dart';
import 'package:faseeh_kids/features/assessment/widgets/playful_design_kit.dart';
import 'package:faseeh_kids/features/lessons/widgets/arabic_letter_tracing_canvas.dart';
import 'question_choice_tiles.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'question_renderer_find_builders.dart';
part 'question_renderer_pos_builders.dart';
part 'question_renderer_seq_builders.dart';

/// عارض تفاعلي عالمي المستوى لجميع أنواع التمارين الـ ١٣
/// يجمع بين: رفيقنا «صقر فصيح» المتفاعل، وبطاقات ثلاثية الأبعاد ملموسة بأسلوب Duolingo ABC،
/// وتوزيع بصري متوازن من أصغر الهواتف القديمة (320×533) حتى أكبر التابلت (960×1600)
class InteractiveQuestionBody extends StatefulWidget {
  final GeneratedQuestion question;
  final bool allowRetry;
  final ValueChanged<String?> onPlayAudio;
  final void Function({required bool isCorrect}) onAttempt;
  final VoidCallback onQuestionSolved;

  const InteractiveQuestionBody({
    super.key,
    required this.question,
    required this.allowRetry,
    required this.onPlayAudio,
    required this.onAttempt,
    required this.onQuestionSolved,
  });

  @override
  State<InteractiveQuestionBody> createState() => _InteractiveQuestionBodyState();
}

class _InteractiveQuestionBodyState extends State<InteractiveQuestionBody> {
  void _applyState(VoidCallback fn) => setState(fn);

  bool _solved = false;
  bool _hadWrongAttempt = false;
  String? _selectedChoiceId;
  final Set<String> _wrongChoiceIds = {};
  final Set<String> _foundTargetIds = {};
  final List<int> _assembledIndices = [];
  bool _sequenceWrongFlash = false;

  @override
  void didUpdateWidget(covariant InteractiveQuestionBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _resetState();
    }
  }

  void _resetState() {
    _solved = false;
    _hadWrongAttempt = false;
    _selectedChoiceId = null;
    _wrongChoiceIds.clear();
    _foundTargetIds.clear();
    _assembledIndices.clear();
    _sequenceWrongFlash = false;
  }

  FalconMood get _falconMood {
    if (_solved) return FalconMood.celebrating;
    if (_hadWrongAttempt) return FalconMood.encouraging;
    return FalconMood.thinking;
  }

  void _handleSingleChoiceTap(QuestionChoice choice) {
    if (_solved) return;
    HapticFeedback.selectionClick();
    if (choice.audioPath != null && choice.audioPath!.isNotEmpty) {
      widget.onPlayAudio(choice.audioPath);
    }

    if (choice.isCorrect) {
      setState(() {
        _solved = true;
        _selectedChoiceId = choice.id;
      });
      widget.onAttempt(isCorrect: true);
      widget.onQuestionSolved();
    } else {
      setState(() {
        _hadWrongAttempt = true;
        _selectedChoiceId = choice.id;
        _wrongChoiceIds.add(choice.id);
      });
      widget.onAttempt(isCorrect: false);
      if (!widget.allowRetry) {
        setState(() => _solved = true);
        widget.onQuestionSolved();
      }
    }
  }

  void _handleMultiFindTap(QuestionChoice choice) {
    if (_solved) return;
    if (_foundTargetIds.contains(choice.id) ||
        _wrongChoiceIds.contains(choice.id)) {
      return;
    }
    HapticFeedback.selectionClick();

    if (choice.isCorrect) {
      final totalTargets =
          widget.question.choices.where((c) => c.isCorrect).length;
      setState(() {
        _foundTargetIds.add(choice.id);
      });
      if (_foundTargetIds.length >= totalTargets) {
        setState(() => _solved = true);
        widget.onAttempt(isCorrect: true);
        widget.onQuestionSolved();
      }
    } else {
      setState(() {
        _hadWrongAttempt = true;
        _wrongChoiceIds.add(choice.id);
      });
      widget.onAttempt(isCorrect: false);
    }
  }

  void _handleSequencePoolTap(int poolIndex) {
    if (_solved || _assembledIndices.contains(poolIndex)) return;
    HapticFeedback.lightImpact();

    final q = widget.question;
    setState(() {
      _sequenceWrongFlash = false;
      _assembledIndices.add(poolIndex);
    });

    if (_assembledIndices.length == q.correctSequence.length) {
      final built = _assembledIndices.map((i) => q.sequenceItems[i]).toList();
      bool allMatch = true;
      for (int i = 0; i < built.length; i++) {
        if (built[i] != q.correctSequence[i]) {
          allMatch = false;
          break;
        }
      }
      if (allMatch) {
        setState(() => _solved = true);
        widget.onAttempt(isCorrect: true);
        widget.onQuestionSolved();
      } else {
        setState(() {
          _hadWrongAttempt = true;
          _sequenceWrongFlash = true;
        });
        widget.onAttempt(isCorrect: false);
        Future.delayed(const Duration(milliseconds: 650), () {
          if (mounted && !_solved) {
            setState(() {
              _assembledIndices.clear();
              _sequenceWrongFlash = false;
            });
          }
        });
      }
    }
  }

  void _removeAssembledSlot(int slotPos) {
    if (_solved) return;
    HapticFeedback.selectionClick();
    setState(() {
      _sequenceWrongFlash = false;
      _assembledIndices.removeAt(slotPos);
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final isCompact = maxW < 360;
        final isWide = maxW >= 580;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── فقاعة صقر فصيح المتفاعلة مع التوجيه الصوتي ──
            FalconCompanionBubble(
              mood: _falconMood,
              badgeAr: _solved
                  ? 'أَحْسَنْتَ يَا بَطَلُ! 🌟'
                  : (_hadWrongAttempt
                      ? 'قَرِيبٌ جِدًّا! جَرِّبْ مَرَّةً أُخْرَى 💪'
                      : q.promptBadgeAr),
              messageAr: q.instructionAr,
              accent: _solved ? PlayfulPalette.emerald : q.accentColor,
              onTapAudio: () => widget.onPlayAudio(q.audioPath),
            ),
            SizedBox(height: isCompact ? 14 : (isWide ? 22 : 18)),

            // ── المسرح التفاعلي لكل تمرين (١٣ نوعاً) ──
            _buildExerciseContent(context, q, maxW, isCompact, isWide),
          ],
        );
      },
    );
  }

  Widget _buildExerciseContent(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    switch (q.type) {
      case ExerciseType.findAndTapGrid:
        return _buildFindGrid(context, q, maxW, isCompact, isWide);
      case ExerciseType.circleMatchLetter:
        return _buildCircleMatch(context, q, maxW, isCompact, isWide);
      case ExerciseType.similarLettersSpot:
        return _buildSimilarSpot(context, q, maxW, isCompact, isWide);
      case ExerciseType.oddOneOut:
        return _buildOddOneOut(context, q, maxW, isCompact, isWide);
      case ExerciseType.chooseLetterForm:
        return _buildChooseForm(context, q, maxW, isCompact, isWide);
      case ExerciseType.identifyLetterPosition:
        return _buildIdentifyPosition(context, q, maxW, isCompact);
      case ExerciseType.chooseHaraka:
        return _buildChooseHaraka(context, q, maxW, isCompact, isWide);
      case ExerciseType.matchPictureToLetter:
        return _buildMatchPicture(context, q, maxW, isCompact, isWide);
      case ExerciseType.unscrambleWord:
        return _buildSequenceAssembler(
          context,
          q,
          maxW,
          isCompact,
          isWide,
          isSentence: false,
        );
      case ExerciseType.joinLettersToWord:
        return _buildJoinLetters(context, q, maxW, isCompact, isWide);
      case ExerciseType.missingLetterInWord:
        return _buildMissingLetter(context, q, maxW, isCompact, isWide);
      case ExerciseType.buildSentence:
        return _buildSequenceAssembler(
          context,
          q,
          maxW,
          isCompact,
          isWide,
          isSentence: true,
        );
      case ExerciseType.tracingDrill:
        return _buildTracingDrill(context, q, maxW, isCompact, isWide);
    }
  }

}
