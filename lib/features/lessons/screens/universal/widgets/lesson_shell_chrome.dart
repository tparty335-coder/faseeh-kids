import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Placeholder محطة — يُستبدل بالمحطة الحقيقية عند بناء كل محطة
// ─────────────────────────────────────────────────────────────────────────────

class StationPlaceholderView extends StatelessWidget {
  final int stationIndex;
  final String stationName;
  final String emoji;
  final String letter;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  const StationPlaceholderView({
    super.key,
    required this.stationIndex,
    required this.stationName,
    required this.emoji,
    required this.letter,
    required this.isLast,
    required this.onNext,
    this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            stationName,
            style: const TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryDay,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'حَرْفُ ($letter) — قِيدَ الْبِنَاءِ 🔧',
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onPrevious != null) ...[
                ElevatedButton.icon(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('السَّابِقُ',
                      style: TextStyle(fontFamily: 'NotoNaskhArabic')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppSemanticColors.blueDeep,
                    foregroundColor: Colors.white,
                    elevation: 4,
                  ),
                ),
                const SizedBox(width: 16),
              ],
              ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.forestGreen,
                  foregroundColor: Colors.white,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isLast ? 'إِنْهَاءُ الدَّرْسِ' : 'التَّالِي',
                      style: const TextStyle(fontFamily: 'NotoNaskhArabic'),
                    ),
                    const SizedBox(width: 6),
                    Icon(isLast
                        ? Icons.check_circle_rounded
                        : Icons.arrow_forward_rounded),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// شريط التنقل السفلي الشامل — 7 محطات
// ─────────────────────────────────────────────────────────────────────────────

class UniversalTrainNavBar extends StatelessWidget {
  final int activeStationIndex;
  final Color topBarColor;
  final String letter;
  final ValueChanged<int> onStationSelected;

  const UniversalTrainNavBar({
    super.key,
    required this.activeStationIndex,
    required this.topBarColor,
    required this.letter,
    required this.onStationSelected,
  });

  static const List<IconData> _icons = [
    Icons.flag_rounded,
    Icons.auto_stories_rounded,
    Icons.record_voice_over_rounded,
    Icons.text_fields_rounded,
    Icons.edit_rounded,
    Icons.library_books_rounded,
    Icons.sports_esports_rounded,
  ];

  static const List<String> _labels = [
    'الْأَهْدَافُ',
    'الْقِصَّةُ',
    'الْأَصْوَاتُ',
    'الْمُدُودُ',
    'الْكِتَابَةُ',
    'الْكَلِمَاتُ',
    'الْأَلْعَابُ',
  ];

  static const List<Color> _stationColors = [
    AppSemanticColors.pumpkinOrange,
    AppSemanticColors.plumPurple,
    AppSemanticColors.burntOrange,
    AppSemanticColors.blueDeep,
    AppSemanticColors.cyanDeep,
    AppSemanticColors.forestGreen,
    AppSemanticColors.berryPink,
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return Container(
      height: isTablet ? 74 : 64,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: topBarColor.withValues(alpha: 0.22),
            width: 2,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final isActive = i == activeStationIndex;
          final stColor = _stationColors[i];
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onStationSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 6 : 3,
                  vertical: isTablet ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: isActive ? stColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: stColor.withValues(alpha: 0.32),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _icons[i],
                        size: isTablet ? 26 : 21,
                        color: isActive ? Colors.white : stColor.withValues(alpha: 0.72),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _labels[i],
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: isTablet ? 12 : 10,
                          fontWeight: isActive ? FontWeight.w900 : FontWeight.w700,
                          color: isActive ? Colors.white : AppSemanticColors.slateMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

