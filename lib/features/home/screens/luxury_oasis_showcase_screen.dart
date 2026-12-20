import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/lessons/logic/lesson_provider.dart';
import 'package:faseeh_kids/services/audio_manager.dart';
import 'package:faseeh_kids/services/audio_registry.dart';
import 'package:faseeh_kids/features/home/widgets/luxury_oasis_parts.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class LuxuryOasisShowcaseScreen extends ConsumerStatefulWidget {
  const LuxuryOasisShowcaseScreen({super.key});

  @override
  ConsumerState<LuxuryOasisShowcaseScreen> createState() =>
      _LuxuryOasisShowcaseScreenState();
}

class _LuxuryOasisShowcaseScreenState
    extends ConsumerState<LuxuryOasisShowcaseScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final ScrollController _scrollController = ScrollController();

  final List<String> _letters = ['أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د'];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlockedUnits = ref.watch(unlockedUnitsProvider);
    final currentUnit = ref.watch(currentUnitProvider);
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;

    const double stepHeight = 220.0;
    final double totalHeight = _letters.length * stepHeight + 400.0;
    final double amplitude = (screenWidth * 0.28).clamp(90.0, 160.0);

    // Calculate node coordinates along S-curve
    List<Offset> getOasisPositions() {
      final centerX = screenWidth / 2;
      return List.generate(_letters.length, (index) {
        final y = totalHeight - (index * stepHeight + 260.0);
        final x = centerX + math.sin(index * 0.9) * amplitude;
        return Offset(x, y);
      });
    }

    final positions = getOasisPositions();

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Stack(
          children: [
            // ─── 1. Deep Arabian Night Desert Background ───
            Positioned.fill(
              child: CustomPaint(
                painter: NightSkyAndDunesPainter(pulse: _pulseController),
              ),
            ),

            // ─── 2. Scrollable S-Curve Oasis River & Islands ───
            SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 120, bottom: 160),
              child: SizedBox(
                height: totalHeight,
                width: screenWidth,
                child: Stack(
                  children: [
                    // Dynamic Golden Path & Flowing Streams
                    CustomPaint(
                      size: Size(screenWidth, totalHeight),
                      painter: LuxuryGoldenPathPainter(
                        positions: positions,
                        pulse: _pulseController,
                      ),
                    ),

                    // Interactive Oasis Nodes
                    ...List.generate(_letters.length, (index) {
                      final pos = positions[index];
                      final letter = _letters[index];
                      final isUnlocked = unlockedUnits.contains(letter);
                      final isCurrent = letter == currentUnit || (index == 0 && currentUnit == 'أ');

                      return Positioned(
                        left: pos.dx - 90,
                        top: pos.dy - 90,
                        child: LuxuryOasisNode(
                          letter: letter,
                          index: index,
                          isCurrent: isCurrent,
                          isUnlocked: isUnlocked,
                          pulse: _pulseController,
                          onTap: () {
                            if (isUnlocked) {
                              final arabicLetter = arabicLetters.firstWhere(
                                (l) => l.letter == letter,
                                orElse: () => arabicLetters[0],
                              );
                              ref.read(currentLessonProvider.notifier).setLetter(arabicLetter);
                              final key = AudioRegistry.letterKeyFromChar(letter);
                              AudioManager.instance.playByKey('letter_$key');
                              context.push('/lesson/$letter');
                            }
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ─── 3. Frosted Glassmorphic Top HUD ───
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Progress & Unit Glass Card (Top Left)
                  _buildGlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppSemanticColors.sunYellow, AppSemanticColors.tangerine],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppSemanticColors.sunYellow.withValues(alpha: 0.4),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.star_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'رِحْلَةُ الْحُرُوفِ الْعَرَبِيَّةِ',
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFE082),
                              ),
                            ),
                            const SizedBox(height: 3),
                            SizedBox(
                              width: 110,
                              height: 6,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: (unlockedUnits.length / 28).clamp(0.05, 1.0),
                                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                                  valueColor: const AlwaysStoppedAnimation(AppSemanticColors.sunYellow),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Header Badge (Top Right: "واحات")
                  _buildGlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'وَاحَاتُ فَصِيحْ',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('🌴', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ─── 4. Left Floating Navigation Rail ───
            Positioned(
              right: 16,
              top: size.height * 0.32,
              child: _buildGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                borderRadius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildRailIcon(Icons.home_rounded, isSelected: true),
                    const SizedBox(height: 16),
                    _buildRailIcon(Icons.grid_view_rounded, isSelected: false),
                    const SizedBox(height: 16),
                    _buildRailIcon(Icons.auto_stories_rounded, isSelected: false),
                    const SizedBox(height: 16),
                    _buildRailIcon(Icons.military_tech_rounded, isSelected: false),
                  ],
                ),
              ),
            ),

            // ─── 5. Bottom Floating Luxury Nav Bar ───
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back / Map Button
                  _buildGlassCard(
                    padding: const EdgeInsets.all(12),
                    borderRadius: 20,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFFE082), size: 20),
                  ),

                  // Center Floating Falcon Button
                  _buildGlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                    borderRadius: 30,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.people_alt_rounded, color: Colors.white70, size: 22),
                        const SizedBox(width: 20),
                        // Glowing Center Gold Badge
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Color(0xFFFFF176), AppSemanticColors.goldWarm, AppSemanticColors.tangerine],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppSemanticColors.sunYellow.withValues(alpha: 0.6),
                                blurRadius: 18,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('🦅', style: TextStyle(fontSize: 38)),
                          ),
                        ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1.05, 1.05),
                              duration: 1800.ms,
                            ),
                        const SizedBox(width: 20),
                        const Icon(Icons.settings_rounded, color: Colors.white70, size: 22),
                      ],
                    ),
                  ),

                  // Level Badge (Bottom Left)
                  _buildGlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    borderRadius: 20,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'المستوى ١',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFE082),
                          ),
                        ),
                        SizedBox(width: 6),
                        Text('🏆', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRailIcon(IconData icon, {required bool isSelected}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isSelected ? AppSemanticColors.sunYellow.withValues(alpha: 0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isSelected ? Border.all(color: AppSemanticColors.sunYellow, width: 1.5) : null,
      ),
      child: Icon(
        icon,
        color: isSelected ? AppSemanticColors.sunYellow : Colors.white60,
        size: 22,
      ),
    );
  }

  Widget _buildGlassCard({
    required Widget child,
    EdgeInsetsGeometry? padding,
    double borderRadius = 20,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: AppSemanticColors.slateTitle.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: AppSemanticColors.sunYellow.withValues(alpha: 0.45),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: AppSemanticColors.sunYellow.withValues(alpha: 0.08),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
