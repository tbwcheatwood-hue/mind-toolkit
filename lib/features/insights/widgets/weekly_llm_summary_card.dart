import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/llm/local_llm_service.dart';
import '../../settings/settings_sheet.dart';
import '../controllers/insights_summary_controller.dart';

class WeeklyLlmSummaryCard extends ConsumerWidget {
  const WeeklyLlmSummaryCard({
    super.key,
    required this.diaryEntries,
    required this.diaryCards,
    required this.thoughtRecords,
    required this.skillLogs,
  });

  final List<DiaryEntry> diaryEntries;
  final List<DiaryCard> diaryCards;
  final List<ThoughtRecord> thoughtRecords;
  final List<SkillSessionLog> skillLogs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final llmConfig =
        ref.watch(localLlmConfigProvider).asData?.value ?? const LocalLlmConfig();
    final state = ref.watch(insightsSummaryControllerProvider);
    final controller = ref.read(insightsSummaryControllerProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '7-Day Local AI Pattern Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        llmConfig.enabled
                            ? 'Runs locally via ${llmConfig.provider.label}'
                            : 'Local LLM is currently off',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!llmConfig.enabled)
                  TextButton.icon(
                    onPressed: () => showSettingsSheet(context, ref),
                    icon: const Icon(Icons.tune, size: 16),
                    label: const Text('Enable Local LLM'),
                  )
                else if (state.generating)
                  OutlinedButton.icon(
                    onPressed: controller.cancel,
                    icon: const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    label: const Text('Cancel'),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: () => controller.generateWeeklySummary(
                      config: llmConfig,
                      diaryEntries: diaryEntries,
                      diaryCards: diaryCards,
                      thoughtRecords: thoughtRecords,
                      skillLogs: skillLogs,
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: const Text('Summarize 7D'),
                  ),
              ],
            ),
            if (state.error != null) ...[
              const SizedBox(height: 10),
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
                    Text(state.error!, style: const TextStyle(fontSize: 13)),
                    if (state.error!.contains('988')) ...[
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
            if (state.summary != null) ...[
              const SizedBox(height: 10),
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
                      state.generating
                          ? 'Streaming 7-day summary...'
                          : 'Local Summary (not therapy):',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.lavender,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(state.summary!),
                    if (!state.generating)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: controller.dismiss,
                          child: const Text('Dismiss'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
