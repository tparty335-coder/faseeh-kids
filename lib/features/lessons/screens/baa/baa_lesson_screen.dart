import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/baa_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/letter_lesson_shell_screen.dart';

/// شاشة درس حرف الباء (ب) — تعمل على المحرك الموحّد (LetterLessonShellScreen)
/// مطابقة بصرياً وهيكلياً 100% لجميع الحروف الـ 28 (أ ← ي)
class BaaLessonScreen extends StatelessWidget {
  final int initialStationIndex;

  const BaaLessonScreen({
    super.key,
    this.initialStationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return LetterLessonShellScreen(
      manifest: baaManifest,
      initialStationIndex: initialStationIndex,
    );
  }
}
