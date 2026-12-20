import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/features/lessons/screens/sequence_widgets/long_vowels_data.dart';
part 'long_vowels_views.dart';

class LongVowelsSequenceWidget extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final String letterChar;
  final bool isActive;

  const LongVowelsSequenceWidget({
    super.key,
    required this.onNext,
    required this.onPrevious,
    required this.letterChar,
    this.isActive = true,
  });

  @override
  State<LongVowelsSequenceWidget> createState() => _LongVowelsSequenceWidgetState();
}

class _LongVowelsSequenceWidgetState extends State<LongVowelsSequenceWidget> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _audioPlayId = 0;

  // ─────────────────────────────────────────────────────────────────────────
  // صفحات المدود: الصفحة 0 هي شرح معنى المد وأنواعه، ثم أمثلة الأسطوانة الثلاثة
  // ─────────────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> get _pages => getLongVowelsPagesForLetter(widget.letterChar);


  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _triggerAutoPlay();
    }
  }

  @override
  void didUpdateWidget(covariant LongVowelsSequenceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _triggerAutoPlay();
    }
  }

  void _triggerAutoPlay() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _playPageAudio(_pages[_currentPage]);
    });
  }

  @override
  void dispose() {
    _audioPlayId++;
    _pageController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  void _playPageAudio(Map<String, dynamic> page) async {
    final playId = ++_audioPlayId;
    try {
      final path = page['audioFile'] as String;
      final followUpPath =
          (page['secondAudioFile'] as String?) ?? (page['wordAudio'] as String?);
      await AudioService.instance.playSequenceAndWait(
        [
          AudioClipSpec(path),
          if (followUpPath != null && followUpPath.isNotEmpty)
            AudioClipSpec(followUpPath),
        ],
        interruptCurrent: true,
      );
      if (!mounted || playId != _audioPlayId) return;
    } catch (e) {
      debugPrint('Madd audio error: $e');
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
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
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width > 600;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // ─── 1. شريط العنوان العلوي ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDay,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'الْحَرَكَاتُ الطَّوِيلَةُ — ${_pages[_currentPage]['label']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryDay, size: 28),
                  onPressed: () => _playPageAudio(_pages[_currentPage]),
                ),
              ],
            ),
          ),

          // ─── 2. عرض الصفحات (المقدمة أولاً ثم أمثلة المدود) ───
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
                _playPageAudio(_pages[index]);
              },
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                final page = _pages[index];
                final color = page['color'] as Color;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isTablet ? 560 : double.infinity),
                      child: page['type'] == 'intro'
                          ? _buildIntroPage(page, color)
                          : _buildExamplePage(page, color),
                    ),
                  ),
                );
              },
            ),
          ),

          // ─── 3. أزرار التنقل السفلية ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _previousPage,
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                  label: const Text('السابق',
                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 15, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDay,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                ),

                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_pages.length, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == i ? 24 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _currentPage == i ? AppColors.primaryDay : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      )),
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: _nextPage,
                    label: Text(
                      _currentPage == _pages.length - 1
                          ? 'التالي: الْكَلِمَات'
                          : _currentPage == 0
                              ? 'أَمْثِلَةُ الْمَدِّ'
                              : 'الْمَدُّ التَّالِي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDay,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── بناء صفحة شرح معنى المد وأنواعه الثلاثة ──
}
