import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/features/lessons/screens/sequence_widgets/short_vowels_data.dart';
part 'short_vowels_views.dart';

class ShortVowelsSequenceWidget extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final String letterChar;
  final bool isActive;

  const ShortVowelsSequenceWidget({
    super.key,
    required this.onNext,
    required this.onPrevious,
    required this.letterChar,
    this.isActive = true,
  });

  @override
  State<ShortVowelsSequenceWidget> createState() =>
      _ShortVowelsSequenceWidgetState();
}

class _ShortVowelsSequenceWidgetState extends State<ShortVowelsSequenceWidget> {
  void _applyState(VoidCallback fn) => setState(fn);
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // ─── Data: mirrors original CD ahdaf_a2 / ahdaf_b2 exactly ───────────────
  // الفتحة، الضمة، الكسرة، السكون: أمثلة شاملة لكل حركة
  List<Map<String, dynamic>> get _harakat => getShortVowelsHarakatForLetter(widget.letterChar);

  // الصوت التمهيدي — يُشغَّل مرة واحدة عند فتح المحطة قبل أي شرح
  static String? _getIntroAudioForLetter(String letter) {
    switch (letter) {
      case 'ح':
        return 'audio/letters/short_vowels/haa_h_fatha.mp3';
      case 'خ':
        return 'audio/letters/short_vowels/khaa_fatha.mp3';
      case 'د':
        return 'audio/letters/short_vowels/daal_fatha.mp3';
      case 'ذ':
        return 'audio/letters/short_vowels/dhaal_fatha.mp3';
      case 'ر':
        return 'audio/letters/short_vowels/raa_fatha.mp3';
      case 'ز':
        return 'audio/letters/short_vowels/zaay_fatha.mp3';
      case 'س':
        return 'audio/letters/short_vowels/seen_fatha.mp3';
      case 'ج':
        return 'audio/letters/short_vowels/jeem_fatha.mp3';
      case 'ث':
        return 'audio/letters/short_vowels/thaa_fatha.mp3';
      case 'ت':
        return 'audio/letters/short_vowels/taa_fatha.mp3';
      case 'ب':
        return 'audio/lessons/baa/sounds/baa_fatha.mp3';
      default:
        return null;
    }
  }

  bool _introPlayed = false;


  // Sub-example index per haraka page
  final Map<int, int> _exampleIndex = {0: 0, 1: 0, 2: 0, 3: 0};

  /// رمز إلغاء التشغيل التلقائي — يُزاد عند كل تفاعل يدوي لوقف أي تسلسل صوتي تلقائي معلّق
  int _autoPlayToken = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _triggerAutoPlay();
    }
  }

  @override
  void didUpdateWidget(covariant ShortVowelsSequenceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _triggerAutoPlay();
    }
  }

  void _triggerAutoPlay() {
    final myToken = ++_autoPlayToken;
    Future.delayed(const Duration(milliseconds: 400), () async {
      if (!mounted || myToken != _autoPlayToken) return;
      final intro = _getIntroAudioForLetter(widget.letterChar);
      if (intro != null && !_introPlayed) {
        // يُشغِّل صوت المقدمة ثم ينتظر انتهاءه الفعلي قبل الشرح التالي بلا أي تقطيع
        _introPlayed = true;
        try {
          await AudioService.instance.playExclusiveAndWait(intro);
        } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'short_vowels_audio');
    }
      }
      if (mounted && myToken == _autoPlayToken) {
        _playRuleAudio(_harakat[_currentPage]);
      }
    });
  }

  @override
  void dispose() {
    _autoPlayToken++; // إلغاء أي تشغيل تلقائي معلّق
    _pageController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  void _playRuleAudio(Map<String, dynamic> haraka) async {
    _autoPlayToken++; // إلغاء التشغيل التلقائي المعلّق عند الضغط اليدوي
    await AudioService.instance.stop();
    try {
      await AudioService.instance.playAsset(haraka['ruleAudio'] as String);
    } catch (e) {
      debugPrint('Rule audio error: $e');
    }
  }

  void _playExampleAudio(String audioPath) async {
    _autoPlayToken++; // إلغاء التشغيل التلقائي المعلّق عند الضغط اليدوي
    await AudioService.instance.stop();
    try {
      await AudioService.instance.playAsset(audioPath);
    } catch (e) {
      debugPrint('Example audio error: $e');
    }
  }

  void _nextPage() {
    if (_currentPage < _harakat.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      AudioService.instance.stop();
      widget.onNext();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      AudioService.instance.stop();
      widget.onPrevious();
    }
  }

  @override
  @override
  Widget build(BuildContext context) => _buildView(context);
}
