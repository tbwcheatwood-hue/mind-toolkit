import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';

class TrendChartCard extends StatelessWidget {
  const TrendChartCard({super.key, required this.entries});

  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.length < 2) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Log at least 2 check-ins over the past 7 days to display your trend chart.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    LineChartBarData makeLine(
      Color color,
      int Function(DiaryEntry) getter,
    ) {
      return LineChartBarData(
        isCurved: true,
        color: color,
        barWidth: 2.5,
        dotData: const FlDotData(show: true),
        spots: List.generate(
          entries.length,
          (i) => FlSpot(i.toDouble(), getter(entries[i]).toDouble()),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 20, 14),
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 5,
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: 1,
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
                  lineBarsData: [
                    makeLine(AppColors.amber, (e) => e.anxiety),
                    makeLine(AppColors.sosRed, (e) => e.anger),
                    makeLine(AppColors.lavender, (e) => e.sadness),
                    makeLine(AppColors.sage, (e) => e.calm),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 14,
              children: [
                _LegendDot(label: 'Anxiety', color: AppColors.amber),
                _LegendDot(label: 'Anger', color: AppColors.sosRed),
                _LegendDot(label: 'Sadness', color: AppColors.lavender),
                _LegendDot(label: 'Calm', color: AppColors.sage),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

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
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
