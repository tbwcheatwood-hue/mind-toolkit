import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../controllers/breathing_controller.dart';

class BreathingTab extends ConsumerWidget {
  const BreathingTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(breathingControllerProvider);
    final controller = ref.read(breathingControllerProvider.notifier);
    final current = state.currentPhase;
    final targetScale = state.running ? current.$3 : 0.65;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Box (4-4-4-4)'),
                  selected: state.pattern == BreathPattern.box,
                  onSelected: (_) => controller.setPattern(BreathPattern.box),
                ),
                ChoiceChip(
                  label: const Text('4-7-8 Calm'),
                  selected: state.pattern == BreathPattern.fourSevenEight,
                  onSelected: (_) =>
                      controller.setPattern(BreathPattern.fourSevenEight),
                ),
              ],
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 240,
              height: 240,
              child: Center(
                child: AnimatedScale(
                  scale: targetScale,
                  duration: Duration(seconds: state.running ? current.$2 : 1),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.sage.withValues(alpha: 0.22),
                      border: Border.all(color: AppColors.sage, width: 3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.running ? current.$1 : 'Ready',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.running ? '${state.secondsLeft}' : 'Tap Start',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(color: AppColors.copper),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: controller.toggle,
              icon: Icon(state.running ? Icons.stop : Icons.play_arrow),
              label: Text(state.running ? 'Stop' : 'Start Paced Breathing'),
            ),
          ],
        ),
      ),
    );
  }
}
