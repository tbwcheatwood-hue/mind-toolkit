import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BreathPattern { box, fourSevenEight }

class BreathingState {
  const BreathingState({
    this.pattern = BreathPattern.box,
    this.running = false,
    this.phaseIndex = 0,
    this.secondsLeft = 4,
  });

  final BreathPattern pattern;
  final bool running;
  final int phaseIndex;
  final int secondsLeft;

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

  BreathingState copyWith({
    BreathPattern? pattern,
    bool? running,
    int? phaseIndex,
    int? secondsLeft,
  }) {
    return BreathingState(
      pattern: pattern ?? this.pattern,
      running: running ?? this.running,
      phaseIndex: phaseIndex ?? this.phaseIndex,
      secondsLeft: secondsLeft ?? this.secondsLeft,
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
    final next = BreathingState(pattern: pattern);
    state = next.copyWith(secondsLeft: next.phases.first.$2);
  }

  void start() {
    _timer?.cancel();
    state = state.copyWith(
      running: true,
      phaseIndex: 0,
      secondsLeft: state.phases.first.$2,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final phases = state.phases;
      if (state.secondsLeft > 1) {
        state = state.copyWith(secondsLeft: state.secondsLeft - 1);
      } else {
        final nextPhase = (state.phaseIndex + 1) % phases.length;
        state = state.copyWith(
          phaseIndex: nextPhase,
          secondsLeft: phases[nextPhase].$2,
        );
      }
    });
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(
      running: false,
      phaseIndex: 0,
      secondsLeft: state.phases.first.$2,
    );
  }
}

final breathingControllerProvider =
    NotifierProvider.autoDispose<BreathingController, BreathingState>(
  BreathingController.new,
);
