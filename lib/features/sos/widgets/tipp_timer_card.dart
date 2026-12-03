import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../controllers/tipp_timer_controller.dart';

class TippTimerCard extends ConsumerWidget {
  const TippTimerCard({
    super.key,
    required this.onCompleteSession,
  });

  final Future<void> Function({
    required String skillId,
    required String skillTitle,
    int? durationSeconds,
  }) onCompleteSession;

  String _formatSeconds(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<TippTimerState>(tippTimerControllerProvider, (prev, next) {
      if (next.completed && !next.promptHandled && prev?.completed != true) {
        ref.read(tippTimerControllerProvider.notifier).markPromptHandled();
        onCompleteSession(
          skillId: next.preset.id,
          skillTitle: next.preset.title,
          durationSeconds: next.totalSeconds,
        );
      }
    });

    final state = ref.watch(tippTimerControllerProvider);
    final controller = ref.read(tippTimerControllerProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TIPP Quick-Action Timer',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: TippPreset.values.map((preset) {
                return ChoiceChip(
                  label: Text(preset.chipLabel),
                  selected: state.preset == preset,
                  onSelected: (_) => controller.selectPreset(preset),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: CircularProgressIndicator(
                          value: state.progress,
                          strokeWidth: 6,
                          backgroundColor: AppColors.surfaceHigh,
                          color: state.completed
                              ? AppColors.sage
                              : AppColors.copper,
                        ),
                      ),
                      Text(
                        _formatSeconds(state.remainingSeconds),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.preset.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.preset.instruction,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.icon(
                  onPressed: controller.toggleStartPause,
                  icon: Icon(state.running ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    state.running
                        ? 'Pause'
                        : (state.completed ? 'Restart' : 'Start Timer'),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: controller.reset,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reset'),
                ),
                if (state.elapsedSeconds > 0 || state.completed)
                  FilledButton.tonalIcon(
                    onPressed: () => onCompleteSession(
                      skillId: state.preset.id,
                      skillTitle: state.preset.title,
                      durationSeconds: state.elapsedSeconds > 0
                          ? state.elapsedSeconds
                          : state.totalSeconds,
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Log Post-Skill SUDS'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
