import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';
import 'controllers/diary_controller.dart';
import 'widgets/dbt_diary_card_view.dart';
import 'widgets/diary_log_list.dart';
import 'widgets/diary_reflection_banner.dart';
import 'widgets/emotion_slider.dart';
import 'widgets/trend_chart_card.dart';

class DiaryScreen extends ConsumerStatefulWidget {
  const DiaryScreen({super.key});

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  int _modeIndex = 0;

  double _anxiety = 1;
  double _anger = 0;
  double _sadness = 1;
  double _calm = 3;
  final Set<String> _selectedSkills = {};
  final _notesCtrl = TextEditingController();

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
    await ref.read(diaryControllerProvider.notifier).saveEntry(
          anxiety: _anxiety.round(),
          anger: _anger.round(),
          sadness: _sadness.round(),
          calm: _calm.round(),
          skillsUsed: _selectedSkills.toList(),
          notes: _notesCtrl.text,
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

  @override
  Widget build(BuildContext context) {
    final recentAsync = ref.watch(recentDiaryEntriesProvider);
    final allAsync = ref.watch(allDiaryEntriesProvider);
    final llmConfig =
        ref.watch(localLlmConfigProvider).asData?.value ?? const LocalLlmConfig();
    final reflectionState = ref.watch(diaryControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                _modeIndex == 0 ? '30-Second Diary Card' : 'DBT Diary Card',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Quick Log')),
                ButtonSegment(value: 1, label: Text('DBT Card')),
              ],
              selected: {_modeIndex},
              onSelectionChanged: (s) => setState(() => _modeIndex = s.first),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _modeIndex == 0
              ? 'Rate how strongly each emotion showed up today (0 = none, 5 = intense).'
              : 'Track daily sleep, emotions, target urges, and practiced DBT skills.',
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        if (_modeIndex == 1)
          const DbtDiaryCardView()
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EmotionSlider(
                    label: 'Anxiety',
                    value: _anxiety,
                    color: AppColors.amber,
                    onChanged: (v) => setState(() => _anxiety = v),
                  ),
                  EmotionSlider(
                    label: 'Anger',
                    value: _anger,
                    color: AppColors.sosRed,
                    onChanged: (v) => setState(() => _anger = v),
                  ),
                  EmotionSlider(
                    label: 'Sadness',
                    value: _sadness,
                    color: AppColors.lavender,
                    onChanged: (v) => setState(() => _sadness = v),
                  ),
                  EmotionSlider(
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
                      hintText:
                          'Optional 1-line note (e.g., slept poorly, went for a walk)',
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
                  onPressed: reflectionState.reflecting
                      ? null
                      : () => ref
                          .read(diaryControllerProvider.notifier)
                          .reflectOnTrends(
                            llmConfig,
                            recentAsync.asData!.value,
                          ),
                  icon: reflectionState.reflecting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, size: 16),
                  label: Text(
                    reflectionState.reflecting
                        ? 'Reflecting...'
                        : 'Reflect (Local LLM)',
                  ),
                ),
            ],
          ),
          DiaryReflectionBanner(
            providerLabel: llmConfig.provider.label,
            reflection: reflectionState.reflection,
            reflectionError: reflectionState.reflectionError,
            onDismiss: () =>
                ref.read(diaryControllerProvider.notifier).dismissReflection(),
          ),
          const SizedBox(height: 8),
          recentAsync.when(
            loading: () => const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Chart error: $e'),
            data: (entries) => TrendChartCard(entries: entries),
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
            data: (entries) => DiaryLogList(
              entries: entries,
              onDelete: (id) =>
                  ref.read(appDatabaseProvider).deleteDiaryEntry(id),
            ),
          ),
        ],
      ],
    );
  }
}
