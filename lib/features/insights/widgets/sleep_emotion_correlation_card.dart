import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../controllers/insights_analytics.dart';

class SleepEmotionCorrelationCard extends StatelessWidget {
  const SleepEmotionCorrelationCard({
    super.key,
    required this.points,
    required this.correlation,
  });

  final List<SleepEmotionPoint> points;
  final double? correlation;

  String _describeCorrelation(double? r) {
    if (r == null) {
      return 'Log at least 3 DBT Diary Cards with varying sleep/mood ratings to compute correlation.';
    }
    final formatted = r.toStringAsFixed(2);
    if (r <= -0.35) {
      return 'r = $formatted (more sleep tends to pair with lower distress)';
    }
    if (r >= 0.35) {
      return 'r = $formatted (higher sleep hours paired with higher distress in this window)';
    }
    return 'r = $formatted (mild or mixed link between sleep hours and distress)';
  }

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Sleep & Emotion Correlation: Save daily DBT Diary Cards to view sleep hours vs. average distress.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DBT Diary Card: Sleep Hours vs. Avg Distress',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _describeCorrelation(correlation),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 185,
              child: ScatterChart(
                ScatterChartData(
                  minX: 0,
                  maxX: 12,
                  minY: 0,
                  maxY: 5,
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: 1,
                    verticalInterval: 2,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.white.withValues(alpha: 0.06),
                      strokeWidth: 1,
                    ),
                    getDrawingVerticalLine: (_) => FlLine(
                      color: Colors.white.withValues(alpha: 0.06),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 2,
                        reservedSize: 24,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}h',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 24,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  scatterSpots: points
                      .map(
                        (p) => ScatterSpot(
                          p.sleepHours.clamp(0.0, 12.0),
                          p.avgDistress.clamp(0.0, 5.0),
                          dotPainter: FlDotCirclePainter(
                            radius: 6,
                            color: p.avgDistress <= 2.0
                                ? AppColors.sage
                                : AppColors.copper,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
