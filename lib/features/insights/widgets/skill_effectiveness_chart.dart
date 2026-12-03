import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../controllers/insights_analytics.dart';

class SkillEffectivenessChart extends StatelessWidget {
  const SkillEffectivenessChart({super.key, required this.skills});

  final List<SkillEffectiveness> skills;

  @override
  Widget build(BuildContext context) {
    if (skills.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Skill Effectiveness: Practice skills with pre/post SUDS logging to see which tools lower distress the most.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    final maxDrop = skills
        .map((s) => s.averageDrop.abs())
        .fold<double>(1.0, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Average SUDS Reduction per Skill',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...skills.take(8).map((item) {
              final positiveDrop = item.averageDrop >= 0;
              final barColor = positiveDrop ? AppColors.sage : AppColors.amber;
              final fraction =
                  (item.averageDrop.abs() / maxDrop).clamp(0.05, 1.0);
              final labelDrop = positiveDrop
                  ? '-${item.averageDrop.toStringAsFixed(1)}'
                  : '+${item.averageDrop.abs().toStringAsFixed(1)}';

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.skillTitle,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$labelDrop avg (${item.sessions}x)',
                          style: TextStyle(
                            fontSize: 12,
                            color: barColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceHigh,
                        color: barColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
