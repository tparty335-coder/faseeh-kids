import 'package:flutter/material.dart';

class LetterHubVowelPreview {
  final String variant;
  final String display;
  final String label;
  final Color color;
  const LetterHubVowelPreview({
    required this.variant,
    required this.display,
    required this.label,
    required this.color,
  });
}

class LetterHubStationMeta {
  final int index;
  final String title;
  final IconData icon;
  final Color color;
  const LetterHubStationMeta(this.index, this.title, this.icon, this.color);
}

/// زر تعليمي ثلاثي الأبعاد لمسي (Tactile 3D Button) بتباين عالٍ واستجابة فورية للضغط
class LetterHubTactileActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color lipColor;
  final double height;
  final double fontSize;
  final VoidCallback onTap;

  const LetterHubTactileActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.lipColor,
    required this.height,
    required this.fontSize,
    required this.onTap,
  });

  @override
  State<LetterHubTactileActionButton> createState() => LetterHubTactileActionButtonState();
}

class LetterHubTactileActionButtonState extends State<LetterHubTactileActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const lipDepth = 5.0;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: widget.label,
      child: GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(
            top: _pressed ? lipDepth : 0,
            bottom: _pressed ? 0 : lipDepth,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _pressed
                ? null
                : [
                    BoxShadow(
                      color: widget.lipColor,
                      offset: const Offset(0, lipDepth),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: widget.backgroundColor.withValues(alpha: 0.28),
                      offset: const Offset(0, 10),
                      blurRadius: 16,
                    ),
                  ],
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, color: Colors.white, size: widget.fontSize + 7),
                  const SizedBox(width: 8),
                  Text(
                    widget.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
