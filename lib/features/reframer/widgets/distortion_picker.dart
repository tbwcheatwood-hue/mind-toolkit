import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../controllers/reframer_controller.dart';

class DistortionPicker extends StatelessWidget {
  const DistortionPicker({
    super.key,
    required this.selectedDistortions,
    required this.onToggle,
    this.llmEnabled = false,
    this.suggesting = false,
    this.distortionError,
    this.onSuggestDistortions,
    this.onCancelSuggest,
  });

  final Set<String> selectedDistortions;
  final void Function(String key, bool selected) onToggle;
  final bool llmEnabled;
  final bool suggesting;
  final String? distortionError;
  final VoidCallback? onSuggestDistortions;
  final VoidCallback? onCancelSuggest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                '3. Spot the Cognitive Distortion(s)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (llmEnabled)
              suggesting
                  ? TextButton.icon(
                      onPressed: onCancelSuggest,
                      icon: const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      label: const Text('Cancel'),
                    )
                  : TextButton.icon(
                      onPressed: onSuggestDistortions,
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: const Text('Suggest Distortions'),
                    ),
          ],
        ),
        if (distortionError != null) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.sosRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.sosRed.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(distortionError!, style: const TextStyle(fontSize: 12)),
                if (distortionError!.contains('988')) ...[
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sosRed,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => context.push('/sos'),
                    icon: const Icon(Icons.emergency_outlined, size: 16),
                    label: const Text('Open SOS & 988 Support'),
                  ),
                ],
              ],
            ),
          ),
        ],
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
