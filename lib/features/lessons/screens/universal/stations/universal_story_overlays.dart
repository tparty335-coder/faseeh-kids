part of 'universal_story_station.dart';

extension _UniversalStoryOverlays on _UniversalStoryStationState {
  Widget _buildWordFindOverlay(WordFindStoryInteraction wf) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxW = constraints.maxWidth;
        final boxH = constraints.maxHeight;
        const imgAspect = 4.0 / 3.0;
        double dW, dH, ox, oy;
        if (boxW / boxH < imgAspect) {
          dW = boxW;
          dH = boxW / imgAspect;
          ox = 0;
          oy = (boxH - dH) / 2;
        } else {
          dH = boxH;
          dW = boxH * imgAspect;
          ox = (boxW - dW) / 2;
          oy = 0;
        }

        return Stack(
          children: [
            for (final target in wf.targets)
              Positioned(
                left: ox + target.left * dW,
                top: oy + target.top * dH,
                width: (target.right - target.left) * dW,
                height: (target.bottom - target.top) * dH,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onTargetTapped(target, wf),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _foundTargets.contains(target.label)
                            ? Colors.green
                            : (_wrongFeedbackLabel == target.label
                                ? Colors.red
                                : Colors.transparent),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      color: _foundTargets.contains(target.label)
                          ? Colors.green.withValues(alpha: 0.25)
                          : (_wrongFeedbackLabel == target.label
                              ? Colors.red.withValues(alpha: 0.25)
                              : Colors.transparent),
                    ),
                    child: _foundTargets.contains(target.label)
                        ? const Center(
                            child: Icon(Icons.check_circle_rounded,
                                color: Colors.green, size: 36),
                          )
                        : null,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _nextScene() {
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

  Future<void> _onHotspotTapped(HotspotInteraction hotspot) async {
    if (_interactionCompleted) return;
    ++_audioToken;
    _applyState(() => _interactionCompleted = true);
    _confettiController.play();
    try {
      await AudioService.instance.playExclusive(hotspot.revealAudioPath);
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'story_hotspot_audio');
    }
  }

  Future<void> _onMultipleChoiceTap(
      MultipleChoiceInteraction mc, int index) async {
    if (index < 0 || index >= mc.correctAnswers.length) return;
    ++_audioToken;
    final isCorrect = mc.correctAnswers[index];
    _applyState(() {
      _selectedChoiceIndex = index;
      if (isCorrect) _interactionCompleted = true;
    });
    try {
      if (isCorrect) {
        _confettiController.play();
        await AudioService.instance.playExclusive(mc.correctAudioPath);
      } else {
        await AudioService.instance.playExclusive(mc.wrongAudioPath);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'story_mc_audio');
    }
  }

  /// منطقة لمس تفاعلية داخل إطار صورة المشهد (كأرنب الألف المختبئ)
  Widget _buildSceneHotspotOverlay(HotspotInteraction hotspot) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final left = hotspot.left * w;
        final top = hotspot.top * h;
        final spotW = ((hotspot.right - hotspot.left) * w).clamp(48.0, w);
        final spotH = ((hotspot.bottom - hotspot.top) * h).clamp(48.0, h);

        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: spotW,
              height: spotH,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _onHotspotTapped(hotspot),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _interactionCompleted
                          ? Colors.white
                          : Colors.amber.shade400,
                      width: _interactionCompleted ? 3.5 : 3.5,
                    ),
                    color: _interactionCompleted
                        ? Colors.amber.withValues(alpha: 0.92)
                        : Colors.amber.withValues(alpha: 0.22),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          _interactionCompleted
                              ? hotspot.revealEmoji
                              : hotspot.hintText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: _interactionCompleted ? 38 : 30,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black54, blurRadius: 5),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_interactionCompleted &&
                hotspot.revealBannerText != null &&
                hotspot.revealBannerText!.isNotEmpty)
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppSemanticColors.meadowGreen,
                        width: 3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hotspot.revealEmoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hotspot.revealBannerText!,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppSemanticColors.forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// مناطق اللمس الاختيارية فوق صورة المشهد لتمرين الاختيار المتعدد (كبقرة الباء)
  Widget _buildSceneMultipleChoiceHotspots(MultipleChoiceInteraction mc) {
    final spots = mc.choiceHotspots;
    if (spots == null || spots.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            for (int i = 0; i < spots.length; i++)
              Positioned(
                left: spots[i].left * w,
                top: spots[i].top * h,
                width: spots[i].width * w,
                height: spots[i].height * h,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onMultipleChoiceTap(mc, i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: (_interactionCompleted && mc.correctAnswers[i])
                            ? Colors.greenAccent
                            : (_selectedChoiceIndex == i && !mc.correctAnswers[i]
                                ? Colors.redAccent
                                : Colors.amber.withValues(alpha: 0.55)),
                        width: 3,
                      ),
                      color: (_interactionCompleted && mc.correctAnswers[i])
                          ? Colors.green.withValues(alpha: 0.25)
                          : (_selectedChoiceIndex == i && !mc.correctAnswers[i]
                              ? Colors.red.withValues(alpha: 0.22)
                              : Colors.transparent),
                    ),
                  ),
                ),
              ),
            if (_interactionCompleted &&
                mc.successBannerText != null &&
                mc.successBannerText!.isNotEmpty)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppSemanticColors.meadowGreen, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      mc.successBannerText!,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppSemanticColors.forestGreen,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// بطاقة الاختيار المتعدد التفاعلية أسفل الصورة (لا تغطي المشهد المصوّر أبداً)
  Widget _buildMultipleChoiceCard(
      MultipleChoiceInteraction mc, Size screenSize) {
    final isTablet = screenSize.width > 600;
    final hasLabels = mc.choiceLabels != null && mc.choiceLabels!.isNotEmpty;
    final count = hasLabels ? mc.choiceLabels!.length : mc.choiceImagePaths.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 880),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 12,
          vertical: isTablet ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: widget.accentColor, width: 2.2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mc.question,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: isTablet ? 19 : 15,
                fontWeight: FontWeight.w900,
                color: widget.accentColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(count, (i) {
                final isCorrect = i < mc.correctAnswers.length && mc.correctAnswers[i];
                final isSelected = _selectedChoiceIndex == i;
                Color bg = Colors.white;
                Color border = Colors.grey.shade300;
                if ((isSelected && isCorrect) || (_interactionCompleted && isCorrect)) {
                  bg = AppSemanticColors.mintTint;
                  border = AppSemanticColors.meadowGreen;
                } else if (isSelected && !isCorrect) {
                  bg = const Color(0xFFFFEBEE);
                  border = AppSemanticColors.redAccent;
                }

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == count - 1 ? 0 : 8),
                    child: GestureDetector(
                      onTap: () => _onMultipleChoiceTap(mc, i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: isTablet ? 10 : 8,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border, width: 2.2),
                        ),
                        child: hasLabels
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (mc.choiceEmojis != null &&
                                        i < mc.choiceEmojis!.length) ...[
                                      Text(
                                        mc.choiceEmojis![i],
                                        style: TextStyle(
                                          fontSize: isTablet ? 24 : 20,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      mc.choiceLabels![i],
                                      style: TextStyle(
                                        fontFamily: 'NotoNaskhArabic',
                                        fontSize: isTablet ? 18 : 15,
                                        fontWeight: FontWeight.w900,
                                        color: isSelected && !isCorrect
                                            ? Colors.red.shade800
                                            : AppSemanticColors.slateDark,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : SizedBox(
                                height: 64,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: FaseehAssetImage(
                                    mc.choiceImagePaths[i],
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text('${i + 1}',
                                          style: const TextStyle(fontSize: 22)),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
