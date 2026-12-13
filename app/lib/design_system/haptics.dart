import 'package:flutter/services.dart';

/// User setting for vibration strength.
enum HapticStrength { off, light, strong }

/// The Calm haptic vocabulary. Haptics are part of the design system:
/// see docs/design-system/README.md#haptics.
class CalmHaptics {
  const CalmHaptics(this.strength);

  final HapticStrength strength;

  bool get _on => strength != HapticStrength.off;

  /// Count +1.
  Future<void> tick() async {
    if (!_on) return;
    strength == HapticStrength.strong
        ? await HapticFeedback.mediumImpact()
        : await HapticFeedback.lightImpact();
  }

  /// Undo −1: two soft clicks 80 ms apart.
  Future<void> undo() async {
    if (!_on) return;
    await HapticFeedback.selectionClick();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.selectionClick();
  }

  /// Target reached: medium, 120 ms, heavy.
  Future<void> targetReached() async {
    if (!_on) return;
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
  }

  /// Routine step complete: three short pulses, distinct from targetReached.
  Future<void> stepComplete() async {
    if (!_on) return;
    for (var i = 0; i < 3; i++) {
      await HapticFeedback.lightImpact();
      await Future<void>.delayed(const Duration(milliseconds: 90));
    }
  }

  /// Reset confirmed.
  Future<void> reset() async {
    if (_on) await HapticFeedback.heavyImpact();
  }

  /// Lock toggled.
  Future<void> lock() async {
    if (_on) await HapticFeedback.selectionClick();
  }
}
