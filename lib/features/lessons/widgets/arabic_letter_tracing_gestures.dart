part of 'arabic_letter_tracing_canvas.dart';

extension _ArabicLetterTracingGestures on _ArabicLetterTracingCanvasState {
  bool _tryStartStrokeAt(Offset touchPos, Size canvasSize, {required bool fromChain}) {
    if (_isAllCompleted || _currentStrokeIndex >= _strokes.length) return false;
    final stroke = _strokes[_currentStrokeIndex];
    final guidePx = stroke.pathPoints
        .map((p) => Offset(p.dx * canvasSize.width, p.dy * canvasSize.height))
        .toList();
    if (guidePx.isEmpty) return false;

    final startPx = guidePx.first;
    final distToStart = (touchPos - startPx).distance;

    if (stroke.isTapOnly) {
      if (fromChain) return false;
      if (distToStart <= 68.0) {
        _completeCurrentStroke([startPx], fromDrag: false);
        return true;
      }
      _triggerWrongStartShake();
      return false;
    }

    // دائرة التسامح لبداية النقطة (65px للأطفال)؛ في التسلسل المتواصل نطلب قرباً مباشراً من نقطة البداية
    bool isNearStart = distToStart <= (fromChain ? 55.0 : 65.0);
    if (!fromChain && !isNearStart && guidePx.length > 1) {
      if ((touchPos - guidePx[1]).distance <= 60.0) {
        isNearStart = true;
      }
    }

    if (isNearStart) {
      _applyState(() {
        _isDrawing = true;
        _isWrongStartShake = false;
        _canChainFromSamePointer = false;
        _strokeStartedByChain = fromChain;
        _currentDragDistance = 0.0;
        _lastPointerPos = touchPos;
        _currentDrawingPoints.clear();
        _currentDrawingPoints.add(startPx);
        _coveredGuideIndices
          ..clear()
          ..add(0);
        _highestReachedPointIndex = 0;
      });
      return true;
    }

    if (!fromChain) {
      _triggerWrongStartShake();
    }
    return false;
  }

  void _triggerWrongStartShake() {
    _applyState(() {
      _mistakeCount++;
      _isWrongStartShake = true;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _applyState(() => _isWrongStartShake = false);
    });
  }

  void _onCanvasPointerDown(PointerDownEvent event, Size canvasSize) {
    if (_activePointerId != null) return;
    _activePointerId = event.pointer;
    _canChainFromSamePointer = false;
    _tryStartStrokeAt(event.localPosition, canvasSize, fromChain: false);
  }

  void _onCanvasPointerMove(PointerMoveEvent event, Size canvasSize) {
    if (event.pointer != _activePointerId) return;
    if (_isAllCompleted || _currentStrokeIndex >= _strokes.length) {
      _canChainFromSamePointer = false;
      return;
    }

    final touchPos = event.localPosition;

    // إذا أنهى الطفل المقطع المتصل (مثل خط الاتصال ١ ← ٢) وواصل السحب مباشرة صعوداً من ٢ دون رفع إصبعه
    if (!_isDrawing && _canChainFromSamePointer) {
      if (!_tryStartStrokeAt(touchPos, canvasSize, fromChain: true)) {
        return;
      }
    }
    if (!_isDrawing) return;

    final stroke = _strokes[_currentStrokeIndex];
    final guidePx = stroke.pathPoints
        .map((p) => Offset(p.dx * canvasSize.width, p.dy * canvasSize.height))
        .toList();
    if (guidePx.isEmpty) return;

    if (_lastPointerPos != null) {
      _currentDragDistance += (touchPos - _lastPointerPos!).distance;
    }
    _lastPointerPos = touchPos;

    for (int i = 0; i < guidePx.length; i++) {
      final target = guidePx[i];
      if ((touchPos - target).distance <= 65.0) {
        _coveredGuideIndices.add(i);
        if (i > _highestReachedPointIndex) {
          _highestReachedPointIndex = i;
        }
      }
    }

    _applyState(() {
      _currentDrawingPoints.add(touchPos);
    });

    final distToEnd = (touchPos - guidePx.last).distance;
    final minLoopPoints = guidePx.length >= 10 ? (guidePx.length * 0.45).floor() : 1;
    final passedEnough = _coveredGuideIndices.length >= minLoopPoints;
    if (passedEnough && (_highestReachedPointIndex >= guidePx.length - 1 || distToEnd <= 55.0)) {
      _completeCurrentStroke(guidePx, fromDrag: true);
    }
  }

  void _onCanvasPointerUp(PointerUpEvent event, Size canvasSize) {
    if (event.pointer != _activePointerId) return;
    _activePointerId = null;
    _canChainFromSamePointer = false;
    _lastPointerPos = null;

    if (!_isDrawing || _currentStrokeIndex >= _strokes.length) return;

    final stroke = _strokes[_currentStrokeIndex];
    final guidePx = stroke.pathPoints
        .map((p) => Offset(p.dx * canvasSize.width, p.dy * canvasSize.height))
        .toList();

    if (guidePx.isEmpty) return;

    final double adaptiveThreshold = guidePx.length <= 3 ? 0.65 : 0.55;
    final double coverage = _coveredGuideIndices.length / guidePx.length;

    if (coverage >= adaptiveThreshold ||
        _highestReachedPointIndex >= (guidePx.length / 2).floor() ||
        guidePx.length <= 2) {
      _completeCurrentStroke(guidePx, fromDrag: true);
    } else {
      // لم يكمل المقطع بشكل كافٍ -> إعادة المحاولة دون احتساب خطأ على مجرد لمس عابر عند الوصل
      final countMistake = !(_strokeStartedByChain && _currentDragDistance < 16.0);
      _applyState(() {
        if (countMistake) _mistakeCount++;
        _currentDrawingPoints.clear();
        _coveredGuideIndices.clear();
        _highestReachedPointIndex = 0;
        _isDrawing = false;
        _strokeStartedByChain = false;
        _currentDragDistance = 0.0;
      });
    }
  }

  void _onCanvasPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _activePointerId) return;
    _activePointerId = null;
    _canChainFromSamePointer = false;
    _lastPointerPos = null;
    if (!_isDrawing) return;
    _applyState(() {
      _currentDrawingPoints.clear();
      _coveredGuideIndices.clear();
      _highestReachedPointIndex = 0;
      _isDrawing = false;
      _strokeStartedByChain = false;
      _currentDragDistance = 0.0;
    });
  }

  void _completeCurrentStroke(List<Offset> guidePx, {bool fromDrag = false}) {
    _applyState(() {
      _completedStrokePaths.add(List.from(guidePx));
      _currentDrawingPoints.clear();
      _coveredGuideIndices.clear();
      _highestReachedPointIndex = 0;
      _isDrawing = false;
      _strokeStartedByChain = false;
      _currentDragDistance = 0.0;
      _currentStrokeIndex++;
      _canChainFromSamePointer = fromDrag && _activePointerId != null && _currentStrokeIndex < _strokes.length;

      if (_currentStrokeIndex >= _strokes.length) {
        _isAllCompleted = true;
        _earnedStars = _mistakeCount <= 1 ? 3 : (_mistakeCount <= 3 ? 2 : 1);
        _saveStars(_earnedStars);
        final encIdx = (_earnedStars % 3) + 1;
        AudioService.instance.playSequenceAndWait(
          [
            const AudioClipSpec(
              'audio/sfx/celebration.mp3',
              channel: AudioChannel.sfx,
            ),
            AudioClipSpec(
              'audio/common/encourage_$encIdx.mp3',
              channel: AudioChannel.voice,
            ),
          ],
          interruptCurrent: true,
        );
        if (widget.onComplete != null) {
          widget.onComplete!();
        }
      } else {
        AudioService.instance.playAsset(
          'audio/sfx/correct.mp3',
          channel: AudioChannel.sfx,
          interruptCurrent: false,
        );
      }
    });
  }

}
