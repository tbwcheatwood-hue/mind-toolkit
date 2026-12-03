import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/platform/sos_feedback.dart';
import '../controllers/breathing_controller.dart';

class BreathingTab extends ConsumerWidget {
  const BreathingTab({
    super.key,
    required this.onCompleteSession,
  });

  final Future<void> Function({
    required String skillId,
    required String skillTitle,
    int? durationSeconds,
  }) onCompleteSession;

  String _formatElapsed(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(breathingControllerProvider);
    final controller = ref.read(breathingControllerProvider.notifier);
    final current = state.currentPhase;
    final targetScale = state.running ? current.$3 : 0.65;
    final ringColor = switch (current.$1) {
      'Inhale' => AppColors.sage,
      'Hold' => AppColors.amber,
      _ => AppColors.lavender,
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                FilterChip(
                  avatar: Icon(
                    state.audioVisualCue
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    size: 16,
                  ),
                  label: const Text('Audio/Visual Cue'),
                  selected: state.audioVisualCue,
                  onSelected: (_) => controller.toggleAudioVisualCue(),
                ),
                FilterChip(
                  avatar: const Icon(Icons.vibration, size: 16),
                  label: Text(
                    isMobilePlatform ? 'Haptics' : 'Haptics (Mobile)',
                  ),
                  selected: state.hapticsEnabled,
                  onSelected: (_) => controller.toggleHaptics(),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 248,
              height: 248,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (state.audioVisualCue && state.running)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(state.phaseTick),
                      tween: Tween(begin: 1.0, end: 0.0),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, flash, _) {
                        return Container(
                          width: 244,
                          height: 244,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ringColor.withValues(alpha: 0.55 * flash),
                              width: 4,
                            ),
                          ),
                        );
                      },
                    ),
                  CustomPaint(
                    size: const Size(232, 232),
                    painter: _BreathingRingPainter(
                      progress: state.running ? state.phaseProgress : 0,
                      color: ringColor,
                    ),
                  ),
                  AnimatedScale(
                    scale: targetScale,
                    duration: Duration(seconds: state.running ? current.$2 : 1),
                    curve: Curves.easeInOut,
                    child: Container(
                      width: 204,
                      height: 204,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ringColor.withValues(alpha: 0.2),
                        border: Border.all(color: ringColor, width: 3),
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
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Cycles: ${state.completedCycles}  •  Elapsed: ${_formatElapsed(state.elapsedSeconds)}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: controller.toggle,
                  icon: Icon(state.running ? Icons.stop : Icons.play_arrow),
                  label: Text(
                    state.running ? 'Pause' : 'Start Paced Breathing',
                  ),
                ),
                if (state.elapsedSeconds > 0 || state.completedCycles > 0)
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final summary = controller.finishAndReset();
                      final title = summary.pattern == BreathPattern.box
                          ? 'Box Breathing (4-4-4-4)'
                          : '4-7-8 Calm Breathing';
                      await onCompleteSession(
                        skillId: 'sos-breathing-${summary.pattern.name}',
                        skillTitle: title,
                        durationSeconds: summary.elapsedSeconds,
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Finish & Rate SUDS'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BreathingRingPainter extends CustomPainter {
  const _BreathingRingPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - 4;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BreathingRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
