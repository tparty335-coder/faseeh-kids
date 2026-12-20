import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'alif_story_views.dart';

/// ═══════════════════════════════════════════════════════════════════
/// محطة قصة حرف الألف — نسخة مرآة من BaaStoryStation بمشاهد الأسطوانة الأصلية
/// 6 مشاهد متسلسلة + اكتشاف الأرنب التفاعلي في المشهد السادس + نشيد الحرف الأصلي
/// ═══════════════════════════════════════════════════════════════════

class AlifStoryStation extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const AlifStoryStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<AlifStoryStation> createState() => _AlifStoryStationState();
}

class _AlifStoryStationState extends State<AlifStoryStation> {
  final PageController _pageController = PageController();
  int _currentSceneIndex = 0;
  bool _isPlayingAudio = false;
  bool _foundRabbit = false;
  late final ConfettiController _confettiController;

  static const List<Map<String, dynamic>> _scenes = [
    {
      'sceneNumber': 1,
      'title': 'المشهد الأول',
      'caption': 'فِي يَوْمٍ مِنَ الْأَيَّامِ، كَانَ الْأَسَدُ يَسِيرُ فِي الْغَابَةِ يُفَكِّرُ فِي طَعَامِهِ.',
      'image': 'assets/images/lessons/alif/alif_cd_story_1.webp',
      'audio': 'audio/stories/alif_story_1.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 2,
      'title': 'المشهد الثاني',
      'caption': 'فَهُوَ لَمْ يَأْكُلِ الْيَوْمَ شَيْئًا، وَفَجْأَةً شَاهَدَ أَرْنَبًا فِي الطَّرِيقِ.',
      'image': 'assets/images/lessons/alif/alif_cd_story_2.webp',
      'audio': 'audio/stories/alif_story_2.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 3,
      'title': 'المشهد الثالث',
      'caption': 'حَاوَلَ الْأَسَدُ الْجَرْيَ وَرَاءَ الْأَرْنَبِ، وَلَكِنَّهُ فَشِلَ.',
      'image': 'assets/images/lessons/alif/alif_cd_story_3.webp',
      'audio': 'audio/stories/alif_story_3.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 4,
      'title': 'المشهد الرابع',
      'caption': 'وَفَجْأَةً اخْتَفَى الْأَرْنَبُ. قَالَ الْأَسَدُ: أَيْنَ ذَهَبَ الْأَرْنَبُ؟',
      'image': 'assets/images/lessons/alif/alif_cd_story_4.webp',
      'audio': 'audio/stories/alif_story_4.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 5,
      'title': 'المشهد الخامس',
      'caption': 'فَكِّرْ مَعَنَا: أَيْنَ اخْتَفَى الْأَرْنَبُ؟',
      'image': 'assets/images/lessons/alif/alif_cd_story_5.webp',
      'audio': 'audio/stories/alif_story_5.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 6,
      'title': 'المشهد السادس: سؤال الفهم',
      'caption': 'مَنْ يَعْرِفُ مَكَانَ الْأَرْنَبِ يَضْغَطْ عَلَيْهِ!',
      'image': 'assets/images/lessons/alif/alif_cd_story_5.webp',
      'audio': 'audio/stories/alif_story_6.mp3',
      'isInteractive': true,
    },
    {
      'sceneNumber': 7,
      'title': 'المشهد السابع: نشيد الحرف 🎵',
      'caption': 'أَلِفٌ أَرْنَبٌ يَجْرِي يَلْعَبُ .. أَسَدٌ يَزْأَرُ خَلْفَ الْأَرْنَبِ',
      'image': 'assets/images/lessons/alif/alif_cd_story_nasheed.webp',
      'audio': 'audio/stories/alif_nasheed.mp3',
      'isInteractive': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playSceneAudio(_currentSceneIndex);
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pageController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  Future<void> _playSceneAudio(int index) async {
    if (!mounted) return;
    setState(() => _isPlayingAudio = true);
    await AudioService.instance.stop();
    try {
      final audioPath = _scenes[index]['audio'] as String;
      await AudioService.instance.playAsset(audioPath);
    } catch (e) {
      debugPrint('Alif story audio error: $e');
    }
    if (mounted) setState(() => _isPlayingAudio = false);
  }

  void _goToScene(int index) {
    if (index >= 0 && index < _scenes.length) {
      setState(() {
        _currentSceneIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      _playSceneAudio(index);
    }
  }

  void _nextScene() {
    if (_currentSceneIndex == 5 && !_foundRabbit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🐰', style: TextStyle(fontSize: 22)),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'ابحث عن الأرنب المختبئ واضغط عليه أولاً يا بطل!',
                  style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.amber.shade900,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    if (_currentSceneIndex < _scenes.length - 1) {
      _goToScene(_currentSceneIndex + 1);
    } else {
      AudioService.instance.stop();
      widget.onNext();
    }
  }

  void _previousScene() {
    if (_currentSceneIndex > 0) {
      _goToScene(_currentSceneIndex - 1);
    } else {
      AudioService.instance.stop();
      widget.onPrevious();
    }
  }

  Future<void> _onRabbitTapped() async {
    if (_foundRabbit) return;
    setState(() => _foundRabbit = true);
    _confettiController.play();
    await AudioService.instance.stop();
    try {
      await AudioService.instance.playAsset('audio/stories/alif_correct.mp3');
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'alif_story_audio');
    }
  }

  @override
  @override
  Widget build(BuildContext context) => _buildView(context);
}
