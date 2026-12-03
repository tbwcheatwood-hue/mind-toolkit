import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../controllers/reframer_controller.dart';

class DistortionPicker extends StatelessWidget {
  const DistortionPicker({
    super.key,
    required this.selectedDistortions,
    required this.onToggle,
  });

  final Set<String> selectedDistortions;
  final void Function(String key, bool selected) onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Spot the Cognitive Distortion(s)',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: cognitiveDistortions.entries.map((entry) {
            final selected = selectedDistortions.contains(entry.key);
            return Tooltip(
              message: entry.value,
              child: FilterChip(
                label: Text(entry.key),
                selected: selected,
                onSelected: (v) => onToggle(entry.key, v),
              ),
            );
          }).toList(),
        ),
        if (selectedDistortions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: selectedDistortions
                  .map((d) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '$d: ${cognitiveDistortions[d]}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}
