import 'package:flutter/material.dart';
import '../../app/theme.dart';

Color sudsColor(int value) {
  if (value <= 3) return AppColors.sage;
  if (value <= 6) return AppColors.amber;
  return AppColors.sosRed;
}

class SudsSliderRow extends StatelessWidget {
  const SudsSliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final rounded = value.round();
    final color = sudsColor(rounded);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$rounded / 10',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: color,
          label: '$rounded',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

Future<({int? before, int? after})?> showSudsSessionDialog(
  BuildContext context, {
  required String skillTitle,
  int? initialBefore,
}) async {
  var before = (initialBefore ?? 6).clamp(0, 10).toDouble();
  var after = (before - 2).clamp(0, 10).toDouble();

  return showDialog<({int? before, int? after})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final delta = after.round() - before.round();
        final deltaLabel = delta <= 0 ? '$delta' : '+$delta';
        return AlertDialog(
          title: Text('SUDS Check-In: $skillTitle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Optional 0–10 distress rating before & after practicing this skill.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              SudsSliderRow(
                label: 'Distress Before',
                value: before,
                onChanged: (v) => setDialogState(() => before = v),
              ),
              const SizedBox(height: 6),
              SudsSliderRow(
                label: 'Distress After',
                value: after,
                onChanged: (v) => setDialogState(() => after = v),
              ),
              const SizedBox(height: 6),
              Text(
                'Distress change: $deltaLabel',
                style: TextStyle(
                  fontSize: 13,
                  color: delta <= 0 ? AppColors.sage : AppColors.amber,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Skip'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                ctx,
                (before: before.round(), after: after.round()),
              ),
              child: const Text('Save Log'),
            ),
          ],
        );
      },
    ),
  );
}
