import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/sos_feedback.dart';

enum BreathPattern { box, fourSevenEight }

class BreathingState {
  const BreathingState({
    this.pattern = BreathPattern.box,
    this.running = false,
    this.phaseIndex = 0,
    this.secondsLeft = 4,
    this.completedCycles = 0,
    this.elapsedSeconds = 0,
    this.audioVisualCue = true,
    this.hapticsEnabled = true,
    this.phaseTick = 0,
  });

  final BreathPattern pattern;
  final bool running;
  final int phaseIndex;
  final int secondsLeft;
  final int completedCycles;
  final int elapsedSeconds;
  final bool audioVisualCue;
  final bool hapticsEnabled;
  final int phaseTick;

  List<(String, int, double)> get phases => pattern == BreathPattern.box
      ? const [
          ('Inhale', 4, 1.0),
          ('Hold', 4, 1.0),
          ('Exhale', 4, 0.55),
          ('Hold', 4, 0.55),
        ]
      : const [
          ('Inhale', 4, 1.0),
          ('Hold', 7, 1.0),
          ('Exhale Slowly', 8, 0.55),
        ];

  (String, int, double) get currentPhase => phases[phaseIndex];

  double get phaseProgress {
    final total = currentPhase.$2;
    if (total <= 0) return 0;
    return ((total - secondsLeft) / total).clamp(0.0, 1.0);
  }

  BreathingState copyWith({
    BreathPattern? pattern,
    bool? running,
    int? phaseIndex,
    int? secondsLeft,
    int? completedCycles,
    int? elapsedSeconds,
    bool? audioVisualCue,
    bool? hapticsEnabled,
    int? phaseTick,
  }) {
    return BreathingState(
      pattern: pattern ?? this.pattern,
      running: running ?? this.running,
      phaseIndex: phaseIndex ?? this.phaseIndex,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      completedCycles: completedCycles ?? this.completedCycles,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      audioVisualCue: audioVisualCue ?? this.audioVisualCue,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      phaseTick: phaseTick ?? this.phaseTick,
    );
  }
}

class BreathingController extends Notifier<BreathingState> {
  Timer? _timer;

  @override
  BreathingState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });
    return const BreathingState();
  }

  void toggle() {
    if (state.running) {
      stop();
    } else {
      start();
    }
  }

  void setPattern(BreathPattern pattern) {
    _timer?.cancel();
    final next = BreathingState(
      pattern: pattern,
      audioVisualCue: state.audioVisualCue,
      hapticsEnabled: state.hapticsEnabled,
    );
    state = next.copyWith(secondsLeft: next.phases.first.$2);
  }

  void toggleAudioVisualCue() {
    state = state.copyWith(audioVisualCue: !state.audioVisualCue);
  }

  void toggleHaptics() {
    state = state.copyWith(hapticsEnabled: !state.hapticsEnabled);
  }

  void start() {
    _timer?.cancel();
    state = state.copyWith(
      running: true,
      phaseIndex: 0,
      secondsLeft: state.phases.first.$2,
      phaseTick: state.phaseTick + 1,
    );
    triggerSosCue(
      audioVisualCue: state.audioVisualCue,
      hapticsEnabled: state.hapticsEnabled,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tickSecond());
  }

  /// Advances the breathing timer by 1 second (exposed for deterministic unit tests).
  void tickSecond() {
    if (!state.running) return;
    final phases = state.phases;
    final nextElapsed = state.elapsedSeconds + 1;
    if (state.secondsLeft > 1) {
      state = state.copyWith(
        secondsLeft: state.secondsLeft - 1,
        elapsedSeconds: nextElapsed,
      );
      return;
    }

    final nextPhase = (state.phaseIndex + 1) % phases.length;
    final nextCycles =
        nextPhase == 0 ? state.completedCycles + 1 : state.completedCycles;
    state = state.copyWith(
      phaseIndex: nextPhase,
      secondsLeft: phases[nextPhase].$2,
      completedCycles: nextCycles,
      elapsedSeconds: nextElapsed,
      phaseTick: state.phaseTick + 1,
    );
    triggerSosCue(
      audioVisualCue: state.audioVisualCue,
      hapticsEnabled: state.hapticsEnabled,
    );
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(
      running: false,
      phaseIndex: 0,
      secondsLeft: state.phases.first.$2,
    );
  }

  ({int cycles, int elapsedSeconds, BreathPattern pattern}) finishAndReset() {
    final summary = (
      cycles: state.completedCycles,
      elapsedSeconds: state.elapsedSeconds,
      pattern: state.pattern,
    );
    _timer?.cancel();
    state = BreathingState(
      pattern: state.pattern,
      audioVisualCue: state.audioVisualCue,
      hapticsEnabled: state.hapticsEnabled,
      secondsLeft: state.phases.first.$2,
    );
    return summary;
  }
}

final breathingControllerProvider =
    NotifierProvider.autoDispose<BreathingController, BreathingState>(
  BreathingController.new,
);
