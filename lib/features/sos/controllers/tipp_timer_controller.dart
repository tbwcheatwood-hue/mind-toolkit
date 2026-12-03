import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/sos_feedback.dart';

enum TippPreset {
  temperature(
    id: 'sos-tipp-temperature',
    chipLabel: '30s Temp',
    title: 'T — Cold Water / Ice Reset',
    instruction:
        'Hold cold water or an ice pack across your cheeks & eyes while leaning forward.',
    durationSeconds: 30,
  ),
  exercise(
    id: 'sos-tipp-exercise',
    chipLabel: '60s Move',
    title: 'I — Intense Movement',
    instruction:
        'Burn off acute adrenaline with brisk stairs, jumping jacks, or fast walking.',
    durationSeconds: 60,
  ),
  pacedBreathing(
    id: 'sos-tipp-breathing',
    chipLabel: '90s Breathe',
    title: 'P — Slow Exhale Reset',
    instruction:
        'Inhale for 4 seconds, then exhale slowly for 6–8 seconds until the timer finishes.',
    durationSeconds: 90,
  ),
  muscleRelaxation(
    id: 'sos-tipp-pmr',
    chipLabel: '45s Relax',
    title: 'P — Paired Muscle Release',
    instruction:
        'Tense shoulders & hands for 5 seconds on inhale, then release completely on exhale.',
    durationSeconds: 45,
  );

  const TippPreset({
    required this.id,
    required this.chipLabel,
    required this.title,
    required this.instruction,
    required this.durationSeconds,
  });

  final String id;
  final String chipLabel;
  final String title;
  final String instruction;
  final int durationSeconds;
}

class TippTimerState {
  const TippTimerState({
    this.preset = TippPreset.temperature,
    this.running = false,
    this.remainingSeconds = 30,
    this.completed = false,
    this.promptHandled = false,
  });

  final TippPreset preset;
  final bool running;
  final int remainingSeconds;
  final bool completed;
  final bool promptHandled;

  int get totalSeconds => preset.durationSeconds;

  int get elapsedSeconds => (totalSeconds - remainingSeconds).clamp(0, totalSeconds);

  double get progress {
    if (totalSeconds <= 0) return 0;
    return (elapsedSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  TippTimerState copyWith({
    TippPreset? preset,
    bool? running,
    int? remainingSeconds,
    bool? completed,
    bool? promptHandled,
  }) {
    return TippTimerState(
      preset: preset ?? this.preset,
      running: running ?? this.running,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      completed: completed ?? this.completed,
      promptHandled: promptHandled ?? this.promptHandled,
    );
  }
}

class TippTimerController extends Notifier<TippTimerState> {
  Timer? _timer;

  @override
  TippTimerState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });
    return const TippTimerState();
  }

  void selectPreset(TippPreset preset) {
    _timer?.cancel();
    state = TippTimerState(
      preset: preset,
      remainingSeconds: preset.durationSeconds,
    );
  }

  void toggleStartPause() {
    if (state.running) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    _timer?.cancel();
    final startingSeconds =
        state.remainingSeconds <= 0 ? state.totalSeconds : state.remainingSeconds;
    state = state.copyWith(
      running: true,
      remainingSeconds: startingSeconds,
      completed: false,
      promptHandled: false,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tickSecond());
  }

  /// Advances countdown by 1 second (exposed for deterministic unit tests).
  void tickSecond() {
    if (!state.running) return;
    if (state.remainingSeconds > 1) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      return;
    }

    _timer?.cancel();
    state = state.copyWith(
      running: false,
      remainingSeconds: 0,
      completed: true,
    );
    triggerSosCue(audioVisualCue: true, hapticsEnabled: true);
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(running: false);
  }

  void reset() {
    _timer?.cancel();
    state = TippTimerState(
      preset: state.preset,
      remainingSeconds: state.totalSeconds,
    );
  }

  void markPromptHandled() {
    state = state.copyWith(promptHandled: true);
  }
}

final tippTimerControllerProvider =
    NotifierProvider.autoDispose<TippTimerController, TippTimerState>(
  TippTimerController.new,
);
