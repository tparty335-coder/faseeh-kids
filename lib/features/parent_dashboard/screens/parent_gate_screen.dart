import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/core/services/parent_gate_session.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class ParentGateScreen extends ConsumerStatefulWidget {
  final String? targetRoute;

  const ParentGateScreen({super.key, this.targetRoute});

  @override
  ConsumerState<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends ConsumerState<ParentGateScreen> {
  late int num1;
  late int num2;
  late int answer;
  String input = '';
  int failedAttempts = 0;
  bool isLocked = false;
  int lockTimer = 0;
  Timer? _timer;
  String _errorMessage = '';

  static const String _lockoutKey = 'parent_gate_lockout_until';

  @override
  void initState() {
    super.initState();
    _checkPersistentLockout();
  }

  void _checkPersistentLockout() {
    if (!Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
      _generateProblem();
      return;
    }
    final box = Hive.box(AppConstants.parentSettingsBox);
    final lockoutUntilStr = box.get(_lockoutKey) as String?;
    if (lockoutUntilStr != null) {
      final lockoutUntil = DateTime.tryParse(lockoutUntilStr);
      if (lockoutUntil != null && DateTime.now().isBefore(lockoutUntil)) {
        final remainingSeconds = lockoutUntil.difference(DateTime.now()).inSeconds;
        if (remainingSeconds > 0) {
          _startPersistentLockoutTimer(remainingSeconds);
          return;
        }
      }
    }
    _generateProblem();
  }

  void _startPersistentLockoutTimer(int seconds) {
    setState(() {
      isLocked = true;
      lockTimer = seconds;
      _errorMessage = '';
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (lockTimer > 0) {
        setState(() {
          lockTimer--;
        });
      } else {
        if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
          Hive.box(AppConstants.parentSettingsBox).delete(_lockoutKey);
        }
        setState(() {
          isLocked = false;
          failedAttempts = 0;
          _errorMessage = '';
        });
        _generateProblem();
        timer.cancel();
      }
    });
  }

  void _generateProblem() {
    final random = Random();
    num1 = random.nextInt(9) + 2; // 2-10
    num2 = random.nextInt(9) + 2;
    answer = num1 * num2;
    input = '';
  }

  void _handleFailure() {
    setState(() {
      failedAttempts++;
      if (failedAttempts >= 3) {
        _lockOut();
      } else {
        _errorMessage = 'wrong';
        _generateProblem();
      }
    });
  }

  void _lockOut() {
    final lockoutUntil = DateTime.now().add(const Duration(seconds: 60));
    if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
      Hive.box(AppConstants.parentSettingsBox)
          .put(_lockoutKey, lockoutUntil.toIso8601String());
    }

    _startPersistentLockoutTimer(60);
  }

  void _onKeyPress(String key) {
    if (isLocked) return;
    setState(() {
      _errorMessage = '';
      if (input.length < 3) {
        input += key;
      }
    });
    
    if (input.length == answer.toString().length) {
      if (int.tryParse(input) == answer) {
        ParentGateSession.unlock();
        final safeTarget = ParentGateSession.sanitizeTarget(
          widget.targetRoute,
          fallback: AppRouter.parentDashboard,
        );
        context.go(safeTarget);
      } else {
        _handleFailure();
      }
    }
  }

  void _onClear() {
    setState(() {
      input = '';
      _errorMessage = '';
    });
  }

  String _toArabicNumerals(String text) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < english.length; i++) {
      text = text.replaceAll(english[i], arabic[i]);
    }
    return text;
  }

  String _formatNum(ParentStrings s, String text) {
    if (s.locale != ParentLocale.ar) return text;
    return _toArabicNumerals(text);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(parentStringsProvider);
    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              FaseehTopNavBar(
                titleAr: s.gateTitle,
                backLabel: s.back,
                homeLabel: s.home,
                forceRtl: s.isRtl,
                accentColor: AppSemanticColors.amberDeep,
                onColoredBackground: false,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Builder(
              builder: (context) {
                final isShort = context.screenHeight < 640;
                return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isShort ? 16.0 : 24.0,
                vertical: isShort ? 10.0 : 24.0,
              ),
              child: isLocked
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock, size: 64, color: Colors.red),
                        const SizedBox(height: 24),
                        Text(
                          s.gateLockedTitle,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.gateLockedWait(_formatNum(s, lockTimer.toString())),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          s.gateHeading,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.gateSubtitle,
                          style: const TextStyle(fontSize: 16, color: AppSemanticColors.slateMuted),
                        ),
                        SizedBox(height: isShort ? 14 : 32),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_formatNum(s, num1.toString())} × ${_formatNum(s, num2.toString())} = ',
                                style: TextStyle(fontSize: isShort ? 26 : 32, fontWeight: FontWeight.bold),
                              ),
                              Container(
                                width: isShort ? 68 : 80,
                                height: isShort ? 48 : 60,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppSemanticColors.amberDeep, width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white,
                                ),
                                child: Text(
                                  _formatNum(s, input),
                                  style: TextStyle(fontSize: isShort ? 26 : 32, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isShort ? 8 : 16),
                        if (_errorMessage.isNotEmpty)
                          Text(
                            s.gateWrongTry,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppSemanticColors.redDeep,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else
                          Text(
                            s.gateNoTimer,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppSemanticColors.slateMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        SizedBox(height: isShort ? 14 : 32),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: isShort
                                ? 1.85
                                : (context.screenWidth < 400 ? 1.45 : 1.5),
                            crossAxisSpacing: isShort ? 10 : 16,
                            mainAxisSpacing: isShort ? 10 : 16,
                          ),
                          itemCount: 12,
                          itemBuilder: (context, index) {
                            if (index == 9) {
                              return const SizedBox.shrink(); // Empty space
                            }
                            if (index == 11) {
                              return Semantics(
                                button: true,
                                excludeSemantics: true,
                                label: s.gateBackspaceLabel,
                                child: ElevatedButton(
                                  onPressed: _onClear,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade100,
                                    foregroundColor: AppSemanticColors.redDeep,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Icon(Icons.backspace),
                                ),
                              );
                            }
                            final number = index == 10 ? 0 : index + 1;
                            final displayDigit = _formatNum(s, number.toString());
                            return Semantics(
                              button: true,
                              excludeSemantics: true,
                              label: displayDigit,
                              child: ElevatedButton(
                                onPressed: () => _onKeyPress(number.toString()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black87,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: Colors.grey.shade300),
                                  ),
                                ),
                                child: Text(
                                  displayDigit,
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
            );
              },
            ),
          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
