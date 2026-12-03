import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../controllers/insights_analytics.dart';

class DistortionFrequencyCard extends StatelessWidget {
  const DistortionFrequencyCard({super.key, required this.distortions});

  final List<DistortionCount> distortions;

  @override
  Widget build(BuildContext context) {
    if (distortions.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Cognitive Distortions: Tag distortions in Thought Reframer entries to see your most frequent thinking traps.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    final maxCount = distortions.first.count.clamp(1, 999999);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Most Frequent Cognitive Distortions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...distortions.take(8).map((d) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(d.name, style: const TextStyle(fontSize: 13)),
                        Text(
                          '${d.count}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.lavender,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (d.count / maxCount).clamp(0.05, 1.0),
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceHigh,
                        color: AppColors.lavender,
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
