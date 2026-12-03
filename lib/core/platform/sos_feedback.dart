import 'dart:io';
import 'package:flutter/services.dart';

bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;

/// Plays gentle haptic and/or system cue feedback.
/// Mobile haptics are a strict no-op on Linux, Windows, and macOS.
Future<void> triggerSosCue({
  required bool audioVisualCue,
  required bool hapticsEnabled,
}) async {
  if (hapticsEnabled && isMobilePlatform) {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }
  if (audioVisualCue) {
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }
}

/// Triggers a light tap cue on interactive SOS steps (mobile only).
Future<void> triggerLightTapHaptic() async {
  if (!isMobilePlatform) return;
  try {
    await HapticFeedback.selectionClick();
  } catch (_) {}
}
