import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';

class DiaryScreen extends ConsumerStatefulWidget {
  const DiaryScreen({super.key});

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  double _anxiety = 1;
  double _anger = 0;
  double _sadness = 1;
  double _calm = 3;
  final Set<String> _selectedSkills = {};
  final _notesCtrl = TextEditingController();

  bool _reflecting = false;
  String? _reflection;
  String? _reflectionError;

  static const _quickSkills = [
    'Paced Breathing',
    'TIPP',
    '5-4-3-2-1',
    'Thought Reframe',
    'DEAR MAN',
    'Opposite Action',
    'Radical Acceptance',
    'Behavioral Activation',
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    await ref.read(appDatabaseProvider).insertDiaryEntry(
          DiaryEntriesCompanion.insert(
            anxiety: Value(_anxiety.round()),
            anger: Value(_anger.round()),
            sadness: Value(_sadness.round()),
            calm: Value(_calm.round()),
            skillsUsed: Value(_selectedSkills.toList()),
            notes: Value(
              _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
            ),
          ),
        );

    if (!mounted) return;
    setState(() {
      _selectedSkills.clear();
      _notesCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Diary Card logged locally.')),
    );
  }

  Future<void> _reflectOnTrends(
    LocalLlmConfig config,
    List<DiaryEntry> entries,
  ) async {
    setState(() {
      _reflecting = true;
      _reflection = null;
      _reflectionError = null;
    });

    try {
      final result = await ref.read(localLlmServiceProvider).summarizeDiaryTrends(
            config: config,
            entries: entries,
          );
      if (!mounted) return;
      setState(() => _reflection = result);
    } on CrisisKeywordDetectedException {
      if (!mounted) return;
      setState(() {
        _reflectionError =
            'It sounds like you might be going through a crisis. '
            'The local AI reflection is paused—please use SOS / 988 support instead.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reflectionError =
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)';
      });
    } finally {
      if (mounted) setState(() => _reflecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recentAsync = ref.watch(recentDiaryEntriesProvider);
    final allAsync = ref.watch(allDiaryEntriesProvider);
    final llmConfig =
        ref.watch(localLlmConfigProvider).asData?.value ?? const LocalLlmConfig();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '30-Second Diary Card',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Rate how strongly each emotion showed up today (0 = none, 5 = intense).',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EmotionSlider(
                  label: 'Anxiety',
                  value: _anxiety,
                  color: AppColors.amber,
                  onChanged: (v) => setState(() => _anxiety = v),
                ),
                _EmotionSlider(
                  label: 'Anger',
                  value: _anger,
                  color: AppColors.sosRed,
                  onChanged: (v) => setState(() => _anger = v),
                ),
                _EmotionSlider(
                  label: 'Sadness',
                  value: _sadness,
                  color: AppColors.lavender,
                  onChanged: (v) => setState(() => _sadness = v),
                ),
                _EmotionSlider(
                  label: 'Calm',
                  value: _calm,
                  color: AppColors.sage,
                  onChanged: (v) => setState(() => _calm = v),
                ),
                const SizedBox(height: 12),
                Text(
                  'Skills Used Today',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickSkills.map((skill) {
                    final selected = _selectedSkills.contains(skill);
                    return FilterChip(
                      label: Text(skill),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selectedSkills.add(skill);
                          } else {
                            _selectedSkills.remove(skill);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Optional 1-line note (e.g., slept poorly, went for a walk)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveEntry,
                    icon: const Icon(Icons.check),
                    label: const Text('Save Check-In'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '7-Day Emotion Trend',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (llmConfig.enabled &&
                (recentAsync.asData?.value.isNotEmpty ?? false))
              TextButton.icon(
                onPressed: _reflecting
                    ? null
                    : () => _reflectOnTrends(
                          llmConfig,
                          recentAsync.asData!.value,
                        ),
                icon: _reflecting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome, size: 16),
                label: Text(
                  _reflecting ? 'Reflecting...' : 'Reflect (Local LLM)',
                ),
              ),
          ],
        ),
        if (_reflectionError != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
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
                Text(_reflectionError!, style: const TextStyle(fontSize: 13)),
                if (_reflectionError!.contains('988')) ...[
                  const SizedBox(height: 8),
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
        if (_reflection != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.lavender.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7-Day Reflection (${llmConfig.provider.label} — not therapy):',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.lavender,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(_reflection!),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => _reflection = null),
                    child: const Text('Dismiss'),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        recentAsync.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Chart error: $e'),
          data: (entries) => _TrendChartCard(entries: entries),
        ),
        const SizedBox(height: 20),
        Text(
          'Recent Logs',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        allAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (entries) {
            if (entries.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No check-ins yet. Log your first 30-second Diary Card above.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              );
            }
            return Column(
              children: entries.take(15).map((entry) {
                final dateStr =
                    '${entry.entryDate.month}/${entry.entryDate.day} '
                    '${entry.entryDate.hour.toString().padLeft(2, '0')}:'
                    '${entry.entryDate.minute.toString().padLeft(2, '0')}';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      '$dateStr  •  Anx ${entry.anxiety} | Ang ${entry.anger} | Sad ${entry.sadness} | Calm ${entry.calm}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (entry.skillsUsed.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Skills: ${entry.skillsUsed.join(', ')}',
                              style: const TextStyle(color: AppColors.sage),
                            ),
                          ),
                        if (entry.notes != null && entry.notes!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              entry.notes!,
                              style: const TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => ref
                          .read(appDatabaseProvider)
                          .deleteDiaryEntry(entry.id),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _EmotionSlider extends StatelessWidget {
  const _EmotionSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 5,
            divisions: 5,
            activeColor: color,
            label: '${value.round()}',
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 24,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.end,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _TrendChartCard extends StatelessWidget {
  const _TrendChartCard({required this.entries});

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
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ],
    );
  }
}
