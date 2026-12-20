import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/assessment/widgets/playful_design_kit.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class ToyBlockChoiceTile extends StatefulWidget {
  final String label;
  final String? sublabel;
  final bool isSelectedCorrect;
  final bool isSelectedWrong;
  final Color accent;
  final bool compact;
  final bool isWide;
  final double? minHeight;
  final bool showStarBadge;
  final VoidCallback onTap;

  const ToyBlockChoiceTile({
    super.key,
    required this.label,
    this.sublabel,
    required this.isSelectedCorrect,
    required this.isSelectedWrong,
    required this.accent,
    required this.compact,
    required this.isWide,
    this.minHeight,
    this.showStarBadge = false,
    required this.onTap,
  });

  @override
  State<ToyBlockChoiceTile> createState() => ToyBlockChoiceTileState();
}

class ToyBlockChoiceTileState extends State<ToyBlockChoiceTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Color.lerp(Colors.white, widget.accent, 0.06)!;
    Color border = widget.accent.withValues(alpha: 0.78);
    Color lip = widget.accent.withValues(alpha: 0.55);
    Color fg = PlayfulPalette.darken(widget.accent, 0.24);

    if (widget.isSelectedCorrect) {
      bg = PlayfulPalette.emerald;
      border = PlayfulPalette.emeraldDeep;
      lip = PlayfulPalette.emeraldDeep;
      fg = Colors.white;
    } else if (widget.isSelectedWrong) {
      bg = AppSemanticColors.roseTint;
      border = PlayfulPalette.coral;
      lip = PlayfulPalette.coralDeep;
      fg = AppSemanticColors.redDeep;
    }

    final lipDepth = widget.compact ? 4.0 : 6.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        transform: Matrix4.translationValues(0, _pressed ? lipDepth - 1.5 : 0, 0),
        constraints: widget.minHeight != null
            ? BoxConstraints(minHeight: widget.minHeight!)
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 8 : 14,
          vertical: widget.compact ? 8 : 12,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(widget.compact ? 18 : 24),
          border: Border.all(color: border, width: 2.6),
          boxShadow: [
            BoxShadow(
              color: lip,
              offset: Offset(0, _pressed ? 1.5 : lipDepth),
              blurRadius: 0,
            ),
            if (!_pressed)
              BoxShadow(
                color: AppSemanticColors.slateTitle.withValues(alpha: 0.06),
                offset: Offset(0, lipDepth + 5),
                blurRadius: 12,
              ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // لمعة لطيفة أعلى المكعب
            Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: widget.isSelectedCorrect
                      ? Colors.white.withValues(alpha: 0.28)
                      : widget.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: widget.isWide
                            ? context.scaledFont(54, min: 34, max: 66)
                            : context.scaledFont(38, min: 24, max: 48),
                        fontWeight: FontWeight.w900,
                        color: fg,
                      ),
                    ),
                  ),
                ),
                if (widget.sublabel != null && widget.sublabel!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.sublabel!,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(13.5, min: 11, max: 17),
                        fontWeight: FontWeight.w800,
                        color: widget.isSelectedCorrect
                            ? Colors.white.withValues(alpha: 0.94)
                            : AppSemanticColors.slateTextMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (widget.showStarBadge || widget.isSelectedCorrect)
              const Positioned(
                top: 2,
                left: 2,
                child: Icon(
                  Icons.star_rounded,
                  color: AppSemanticColors.brightYellow,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة اختيار موضع الحرف في الكلمة (أول / وسط / آخر) بمؤشر بصري من ٣ خانات بدون كشف شكل الحرف
class PositionChoiceTile extends StatefulWidget {
  final String label;
  final int activeSlotIndex; // 0 = أول (يمين)، 1 = وسط، 2 = آخر (يسار)
  final bool isSelectedCorrect;
  final bool isSelectedWrong;
  final Color accent;
  final bool compact;
  final bool isWide;
  final double minHeight;
  final VoidCallback onTap;

  const PositionChoiceTile({
    super.key,
    required this.label,
    required this.activeSlotIndex,
    required this.isSelectedCorrect,
    required this.isSelectedWrong,
    required this.accent,
    required this.compact,
    required this.isWide,
    required this.minHeight,
    required this.onTap,
  });

  @override
  State<PositionChoiceTile> createState() => PositionChoiceTileState();
}

class PositionChoiceTileState extends State<PositionChoiceTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Color.lerp(Colors.white, widget.accent, 0.06)!;
    Color border = widget.accent.withValues(alpha: 0.78);
    Color lip = widget.accent.withValues(alpha: 0.55);
    Color fg = PlayfulPalette.darken(widget.accent, 0.24);
    Color activeSlotColor = widget.accent;

    if (widget.isSelectedCorrect) {
      bg = PlayfulPalette.emerald;
      border = PlayfulPalette.emeraldDeep;
      lip = PlayfulPalette.emeraldDeep;
      fg = Colors.white;
      activeSlotColor = Colors.white;
    } else if (widget.isSelectedWrong) {
      bg = AppSemanticColors.roseTint;
      border = PlayfulPalette.coral;
      lip = PlayfulPalette.coralDeep;
      fg = AppSemanticColors.redDeep;
      activeSlotColor = PlayfulPalette.coral;
    }

    final lipDepth = widget.compact ? 4.0 : 6.0;
    final slotSize = widget.compact ? 18.0 : (widget.isWide ? 26.0 : 22.0);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        transform: Matrix4.translationValues(0, _pressed ? lipDepth - 1.5 : 0, 0),
        constraints: BoxConstraints(minHeight: widget.minHeight),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 10 : 14,
          vertical: widget.compact ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(widget.compact ? 18 : 24),
          border: Border.all(color: border, width: 2.6),
          boxShadow: [
            BoxShadow(
              color: lip,
              offset: Offset(0, _pressed ? 1.5 : lipDepth),
              blurRadius: 0,
            ),
            if (!_pressed)
              BoxShadow(
                color: AppSemanticColors.slateTitle.withValues(alpha: 0.06),
                offset: Offset(0, lipDepth + 5),
                blurRadius: 12,
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // مؤشر بصري مكاني من ٣ خانات باتجاه القراءة العربي (يمين ← وسط ← يسار)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (slot) {
                final isActive = slot == widget.activeSlotIndex;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? slotSize * 1.35 : slotSize,
                  height: slotSize,
                  decoration: BoxDecoration(
                    color: isActive
                        ? activeSlotColor
                        : (widget.isSelectedCorrect
                            ? Colors.white.withValues(alpha: 0.25)
                            : widget.accent.withValues(alpha: 0.14)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? activeSlotColor
                          : (widget.isSelectedCorrect
                              ? Colors.white.withValues(alpha: 0.55)
                              : widget.accent.withValues(alpha: 0.40)),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: isActive
                      ? Icon(
                          Icons.star_rounded,
                          size: slotSize * 0.62,
                          color: widget.isSelectedCorrect
                              ? PlayfulPalette.emeraldDeep
                              : Colors.white,
                        )
                      : null,
                );
              }),
            ),
            SizedBox(height: widget.compact ? 8 : 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: widget.isWide
                      ? context.scaledFont(23, min: 17, max: 28)
                      : context.scaledFont(19, min: 15, max: 24),
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
