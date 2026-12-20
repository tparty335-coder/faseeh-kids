import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'baa_story_views.dart';

/// ═══════════════════════════════════════════════════════════════════
/// محطة قصة حرف الباء — المعتمدة بدقة الصفر-خطأ من أسطوانة الوزارة الأصلية
/// 6 مشاهد متسلسلة + سؤال تفاعلي ذكي في المشهد الرابع + نشيد الحرف الأصلي
/// ═══════════════════════════════════════════════════════════════════

class BaaStoryStation extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const BaaStoryStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<BaaStoryStation> createState() => _BaaStoryStationState();
}

class _BaaStoryStationState extends State<BaaStoryStation> {
  final PageController _pageController = PageController();
  int _currentSceneIndex = 0;
  bool _isPlayingAudio = false;

  // حالة السؤال التفاعلي في المشهد الرابع
  bool _scene4Answered = false;
  String? _selectedOption; // 'milk', 'clover', 'egg'
  late final ConfettiController _confettiController;

  static const List<Map<String, dynamic>> _scenes = [
    {
      'sceneNumber': 1,
      'title': 'المشهد الأول',
      'caption': 'اَلْفَلَّاحُ رَجُلٌ نَشِيطٌ يَذْهَبُ إِلَى اَلْحَقْلِ مُبَكِّرًا.',
      'image': 'assets/images/lessons/baa/baa_cd_story_1.webp',
      'audio': 'audio/stories/baa_story_1.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 2,
      'title': 'المشهد الثاني',
      'caption': 'وَيَأْخُذُ مَعَهُ بَقَرَةً وَكَلْبَ حِرَاسَةٍ.',
      'image': 'assets/images/lessons/baa/baa_cd_story_2.webp',
      'audio': 'audio/stories/baa_story_2.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 3,
      'title': 'المشهد الثالث',
      'caption': 'فِي اَلْحَقْلِ يَعْمَلُ اَلْفَلَّاحُ بِنَشَاطٍ، وَتَأْكُلُ اَلْبَقَرَةُ اَلْبِرْسِيمَ، وَاَلْبَطُّ يَسْبَحُ فِي اَلْمَاءِ.',
      'image': 'assets/images/lessons/baa/baa_cd_story_3.webp',
      'audio': 'audio/stories/baa_story_3.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 4,
      'title': 'المشهد الرابع: سؤال الفهم',
      'caption': 'مَاذَا نَأْخُذُ مِنَ اَلْبَقَرَةِ؟',
      'image': 'assets/images/lessons/baa/baa_cd_story_4.webp',
      'audio': 'audio/stories/baa_story_4.mp3',
      'isInteractive': true,
    },
    {
      'sceneNumber': 5,
      'title': 'المشهد الخامس',
      'caption': 'وَفِي اَلْمَسَاءِ يَعُودُ اَلْفَلَّاحُ إِلَى بَيْتِهِ مَسْرُورًا.',
      'image': 'assets/images/lessons/baa/baa_cd_story_5.webp',
      'audio': 'audio/stories/baa_story_5.mp3',
      'isInteractive': false,
    },
    {
      'sceneNumber': 6,
      'title': 'المشهد السادس: نشيد الحرف 🎵',
      'caption': 'بَاءٌ بَطَّةْ .. وَضَعَتْ بَيْضَةْ\nخَلْفَ الْبَقَرَةْ .. جَنْبَ الشَّجَرَةْ',
      'image': 'assets/images/lessons/baa/baa_cd_story_6.webp',
      'audio': 'audio/stories/baa_story_6.mp3',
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
      debugPrint('Baa story audio error: $e');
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
    if (_currentSceneIndex == 3 && !_scene4Answered) {
      // إشعار لطيف عند محاولة تخطي السؤال
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🥛', style: TextStyle(fontSize: 22)),
              SizedBox(width: 8),
              Text(
                'اختر الإجابة الصحيحة أولاً يا بطل: ماذا نأخذ من البقرة؟',
                style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 16, fontWeight: FontWeight.bold),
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
      widget.onPrevious();
    }
  }

  // ── منطق السؤال التفاعلي للمشهد الرابع ────────────────────────
  Future<void> _handleOptionSelected(String option) async {
    setState(() => _selectedOption = option);

    if (option == 'milk') {
      // إجابة صحيحة!
      setState(() => _scene4Answered = true);
      _confettiController.play();
      await AudioService.instance.stop();
      // صوت الإجابة الصحيحة الأصلي المفرغ من الأسطوانة: "أحسنت نأخذ من البقرة اللبن ونصنع منه الجبن والزبد"
      await AudioService.instance.playAsset('audio/stories/baa_story_4_correct.mp3');
    } else {
      // إجابة خاطئة — صوت الأسطوانة الأصلي: "حاول مرة أخرى"
      await AudioService.instance.stop();
      await AudioService.instance.playAsset('audio/stories/baa_story_4_wrong.mp3');
    }
  }

  @override
  @override
  Widget build(BuildContext context) => _buildView(context);
}
