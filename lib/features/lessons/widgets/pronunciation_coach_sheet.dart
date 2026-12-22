import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/pronunciation_coach_service.dart';
import 'package:faseeh_kids/core/services/pronunciation_consent_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// Child-friendly, WCAG AA modal sheet for practicing Arabic pronunciation.
///
/// Always uses our 100% human reference audio for playback (zero AI voices).
/// Recording requires explicit parental consent and discards clips immediately.
class PronunciationCoachSheet extends ConsumerStatefulWidget {
  final String displayTarget;
  final String targetText;
  final PronunciationTargetKind targetKind;
  final Color accentColor;
  final VoidCallback onPlayHumanReference;

  const PronunciationCoachSheet({
    super.key,
    required this.displayTarget,
    required this.targetText,
    required this.accentColor,
    required this.onPlayHumanReference,
    this.targetKind = PronunciationTargetKind.letter,
  });

  static Future<void> show(
    BuildContext context, {
    required String displayTarget,
    required String targetText,
    required Color accentColor,
    required VoidCallback onPlayHumanReference,
    PronunciationTargetKind targetKind = PronunciationTargetKind.letter,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PronunciationCoachSheet(
        displayTarget: displayTarget,
        targetText: targetText,
        accentColor: accentColor,
        onPlayHumanReference: onPlayHumanReference,
        targetKind: targetKind,
      ),
    );
  }

  @override
  ConsumerState<PronunciationCoachSheet> createState() =>
      _PronunciationCoachSheetState();
}

enum _CoachPhase { idle, recording, evaluating, result }

class _PronunciationCoachSheetState
    extends ConsumerState<PronunciationCoachSheet> {
  final PronunciationCoachService _service = const PronunciationCoachService();

  _CoachPhase _phase = _CoachPhase.idle;
  double _amplitude = 0.0;
  Timer? _ampTimer;
  Timer? _autoStopTimer;
  PronunciationAssessment? _result;

  @override
  void dispose() {
    _ampTimer?.cancel();
    _autoStopTimer?.cancel();
    if (_phase == _CoachPhase.recording) {
      unawaited(_service.recorder.cancelAndCleanup());
    }
    super.dispose();
  }

  Future<void> _startRecording() async {
    final consent = ref.read(pronunciationConsentProvider);
    final err = await _service.prepareAndStart(consentGranted: consent);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _phase = _CoachPhase.result;
        _result = PronunciationAssessment(status: err);
      });
      return;
    }

    setState(() {
      _phase = _CoachPhase.recording;
      _amplitude = 0.0;
      _result = null;
    });

    _ampTimer?.cancel();
    _ampTimer = Timer.periodic(const Duration(milliseconds: 120), (_) async {
      if (!mounted || _phase != _CoachPhase.recording) return;
      final amp = await _service.recorder.getAmplitude();
      if (mounted && _phase == _CoachPhase.recording) {
        setState(() => _amplitude = amp);
      }
    });

    _autoStopTimer?.cancel();
    _autoStopTimer = Timer(const Duration(milliseconds: 4800), () {
      if (mounted && _phase == _CoachPhase.recording) {
        unawaited(_stopAndEvaluate());
      }
    });
  }

  Future<void> _stopAndEvaluate() async {
    _ampTimer?.cancel();
    _autoStopTimer?.cancel();
    if (_phase != _CoachPhase.recording) return;

    setState(() => _phase = _CoachPhase.evaluating);
    final age = ref.read(childProfilesManagerProvider).activeProfile.age;
    final consent = ref.read(pronunciationConsentProvider);

    final assessment = await _service.stopAndAssess(
      consentGranted: consent,
      targetText: widget.targetText,
      targetKind: widget.targetKind,
      ageGroup: age,
    );

    if (!mounted) return;
    setState(() {
      _phase = _CoachPhase.result;
      _result = assessment;
    });
  }

  String _statusMessage(PronunciationAssessment a) {
    switch (a.status) {
      case PronunciationStatus.success:
        return a.feedbackAr;
      case PronunciationStatus.consentRequired:
        return 'اُطْلُبْ مِنْ مَامَا أَوْ بَابَا تَفْعِيلَ مُدَرِّبِ النُّطْقِ مِنْ لَوْحَةِ الْآبَاءِ.';
      case PronunciationStatus.permissionDenied:
        return 'يَحْتَاجُ التَّطْبِيقُ إِذْنَ الْمِيكْرُوفُونِ لِسَمَاعِ نُطْقِكَ الْجَمِيلِ.';
      case PronunciationStatus.tooQuiet:
        return a.feedbackAr.isNotEmpty
            ? a.feedbackAr
            : 'لَمْ أَسْمَعْكَ جَيِّداً، اقْتَرِبْ قَلِيلاً وَحَاوِلْ مَرَّةً أُخْرَى.';
      case PronunciationStatus.offline:
        return 'تَحَقَّقْ مِنَ الِاتِّصَالِ بِالْإِنْتَرْنِتِ ثُمَّ حَاوِلْ مَرَّةً أُخْرَى.';
      case PronunciationStatus.serviceUnavailable:
        return 'مُدَرِّبُ النُّطْقِ الذَّكِيُّ جَاهِزٌ وَسَيُفَعَّلُ قَرِيباً عَلَى الْخَادِمِ. يُمْكِنُكَ الِاسْتِمَاعُ لِلنُّطْقِ الْبَشَرِيِّ الْآنَ!';
      case PronunciationStatus.rateLimited:
        return 'أَحْسَنْتَ التَّدْرِيبَ! اِسْتَرِحْ قَلِيلاً ثُمَّ عُدْ بَعْدَ دَقَائِقَ.';
      case PronunciationStatus.error:
        return a.feedbackAr.isNotEmpty
            ? a.feedbackAr
            : 'حَدَثَ خَطَأٌ بَسِيطٌ، حَاوِلْ مَرَّةً أُخْرَى.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final consentGranted = ref.watch(pronunciationConsentProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'مُدَرِّبُ النُّطْقِ الْعَرَبِيِّ',
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: widget.accentColor,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 112,
                  height: 112,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.accentColor.withValues(alpha: 0.10),
                    border: Border.all(
                      color: widget.accentColor,
                      width: _phase == _CoachPhase.recording
                          ? 4 + (_amplitude * 6)
                          : 3,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        widget.displayTarget,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 54,
                          fontWeight: FontWeight.w900,
                          color: widget.accentColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Step 1: 100% Human reference playback (always available offline!)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: widget.onPlayHumanReference,
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text(
                      'اِسْمَعِ النُّطْقَ الصَّحِيحَ',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: widget.accentColor,
                      side: BorderSide(color: widget.accentColor, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!consentGranted) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppSemanticColors.amberDeep),
                    ),
                    child: const Text(
                      'لِحِمَايَةِ خُصُوصِيَّةِ الطِّفْلِ: اُطْلُبْ مِنْ مَامَا أَوْ بَابَا تَفْعِيلَ الْمِيكْرُوفُونِ لِمُدَرِّبِ النُّطْقِ مِنْ دَاخِلِ لَوْحَةِ الْآبَاءِ.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4E342E),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.push(
                          '${AppRouter.parentGate}?target=${Uri.encodeComponent(AppRouter.parentDashboard)}',
                        );
                      },
                      icon: const Icon(Icons.lock_open_rounded),
                      label: const Text(
                        'فَتْحُ لَوْحَةِ الْآبَاءِ',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppSemanticColors.amberDeep,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  if (_phase == _CoachPhase.recording)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _stopAndEvaluate,
                        icon: const Icon(Icons.stop_circle_rounded),
                        label: const Text(
                          'أَنْهَيْتُ — قَيِّمْ نُطْقِي',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    )
                  else if (_phase == _CoachPhase.evaluating)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 10),
                          Text(
                            'أَسْتَمِعُ لِنُطْقِكَ الْجَمِيلِ...',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _startRecording,
                        icon: const Icon(Icons.mic_rounded),
                        label: Text(
                          _phase == _CoachPhase.result
                              ? 'حَاوِلْ مَرَّةً أُخْرَى'
                              : 'قُلْهَا أَنْتَ الْآنَ',
                          style: const TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppSemanticColors.tealDeep,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  if (_phase == _CoachPhase.result && _result != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _result!.isOk && _result!.isMatch
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _result!.isOk && _result!.isMatch
                              ? AppSemanticColors.greenDeep
                              : Colors.blueGrey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          if (_result!.isOk) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                3,
                                (i) => Icon(
                                  i < _result!.stars
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: AppSemanticColors.amberDeep,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            _statusMessage(_result!),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF263238),
                              height: 1.5,
                            ),
                          ),
                          if (_result!.tipAr.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              _result!.tipAr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF455A64),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
