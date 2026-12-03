import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../controllers/insights_analytics.dart';

class SudsTrendChart extends StatelessWidget {
  const SudsTrendChart({super.key, required this.points});

  final List<SudsPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Distress (SUDS) Trend: Log at least 2 thought reframes or SOS/Library skill runs with SUDS ratings to plot the trend.',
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
              'Distress (SUDS 0–10) Before vs. After',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 185,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 10,
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: 2,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.white.withValues(alpha: 0.06),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 2,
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
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: AppColors.amber,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: true),
                      spots: List.generate(
                        points.length,
                        (i) => FlSpot(i.toDouble(), points[i].before.toDouble()),
                      ),
                    ),
                    LineChartBarData(
                      isCurved: true,
                      color: AppColors.sage,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: true),
                      spots: List.generate(
                        points.length,
                        (i) => FlSpot(i.toDouble(), points[i].after.toDouble()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 16,
              children: [
                _ChartLegendItem(label: 'SUDS Before', color: AppColors.amber),
                _ChartLegendItem(label: 'SUDS After', color: AppColors.sage),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
