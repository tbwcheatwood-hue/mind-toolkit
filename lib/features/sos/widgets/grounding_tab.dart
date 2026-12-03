import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class GroundingTab extends StatefulWidget {
  const GroundingTab({super.key});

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

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / _steps.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _completed.add(i);
                  } else {
                    _completed.remove(i);
                  }
                });
              },
              secondary: CircleAvatar(
                backgroundColor: AppColors.copper.withValues(alpha: 0.2),
                foregroundColor: AppColors.copper,
                child: Text('${step.$1}'),
              ),
              title: Text(step.$2),
              subtitle: Text(
                step.$3,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(_completed.clear),
            icon: const Icon(Icons.refresh),
            label: const Text('Reset Checklist'),
          ),
        ),
      ],
    );
  }
}
