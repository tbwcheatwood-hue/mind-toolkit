import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/platform/sos_feedback.dart';

class GroundingTab extends StatefulWidget {
  const GroundingTab({
    super.key,
    required this.onCompleteSession,
  });

  final Future<void> Function({
    required String skillId,
    required String skillTitle,
    int? durationSeconds,
  }) onCompleteSession;

  @override
  State<GroundingTab> createState() => _GroundingTabState();
}

class _GroundingTabState extends State<GroundingTab> {
  static const _steps = [
    (
      5,
      'Things you can SEE',
      'Look around and name 5 specific details (colors, shapes, light).',
    ),
    (
      4,
      'Things you can FEEL',
      'Notice physical contact: feet on floor, fabric, air temperature.',
    ),
    (
      3,
      'Things you can HEAR',
      'Listen for background hums, distant traffic, or your own breath.',
    ),
    (
      2,
      'Things you can SMELL',
      'Notice subtle scents around you, or recall two favorite smells.',
    ),
    (
      1,
      'Thing you can TASTE',
      'Take a sip of water or notice the current taste in your mouth.',
    ),
  ];

  final Set<int> _completed = {};
  DateTime? _startedAt;
  bool _promptedForCompletion = false;

  Future<void> _onToggleStep(int index, bool checked) async {
    triggerLightTapHaptic();
    final wasComplete = _completed.length == _steps.length;

    setState(() {
      if (checked) {
        _startedAt ??= DateTime.now();
        _completed.add(index);
      } else {
        _completed.remove(index);
      }
    });

    final nowComplete = _completed.length == _steps.length;
    if (!wasComplete && nowComplete && !_promptedForCompletion) {
      _promptedForCompletion = true;
      final elapsed = _startedAt != null
          ? DateTime.now().difference(_startedAt!).inSeconds
          : null;
      await widget.onCompleteSession(
        skillId: 'sos-grounding-54321',
        skillTitle: '5-4-3-2-1 Grounding',
        durationSeconds: elapsed,
      );
    }
  }

  void _reset() {
    setState(() {
      _completed.clear();
      _startedAt = null;
      _promptedForCompletion = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / _steps.length;
    final allDone = _completed.length == _steps.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '5-4-3-2-1 Sensory Grounding',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${_completed.length} / ${_steps.length} grounded',
              style: TextStyle(
                fontSize: 12,
                color: allDone ? AppColors.sage : AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: AppColors.sage,
          backgroundColor: AppColors.surfaceHigh,
        ),
        const SizedBox(height: 16),
        ...List.generate(_steps.length, (i) {
          final step = _steps[i];
          final checked = _completed.contains(i);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: checked,
              activeColor: AppColors.sage,
              onChanged: (v) => _onToggleStep(i, v == true),
              secondary: CircleAvatar(
                backgroundColor: (checked ? AppColors.sage : AppColors.copper)
                    .withValues(alpha: 0.2),
                foregroundColor: checked ? AppColors.sage : AppColors.copper,
                child: Text('${step.$1}'),
              ),
              title: Text(
                step.$2,
                style: TextStyle(
                  decoration: checked ? TextDecoration.lineThrough : null,
                  color: checked ? AppColors.textMuted : AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                step.$3,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          );
        }),
        if (allDone) ...[
          const SizedBox(height: 6),
          Card(
            color: AppColors.sage.withValues(alpha: 0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: AppColors.sage.withValues(alpha: 0.6)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.sage),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'All 5 senses grounded. Take a slow breath and check your distress level.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: () {
                      final elapsed = _startedAt != null
                          ? DateTime.now().difference(_startedAt!).inSeconds
                          : null;
                      widget.onCompleteSession(
                        skillId: 'sos-grounding-54321',
                        skillTitle: '5-4-3-2-1 Grounding',
                        durationSeconds: elapsed,
                      );
                    },
                    child: const Text('Rate SUDS'),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh),
            label: const Text('Reset Checklist'),
          ),
        ),
      ],
    );
  }
}
