import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/llm/local_llm_service.dart';

class InsightsSummaryState {
  const InsightsSummaryState({
    this.generating = false,
    this.summary,
    this.error,
  });

  final bool generating;
  final String? summary;
  final String? error;

  InsightsSummaryState copyWith({
    bool? generating,
    String? summary,
    bool clearSummary = false,
    String? error,
    bool clearError = false,
  }) {
    return InsightsSummaryState(
      generating: generating ?? this.generating,
      summary: clearSummary ? null : (summary ?? this.summary),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class InsightsSummaryController extends Notifier<InsightsSummaryState> {
  LlmCancellationToken? _token;

  @override
  InsightsSummaryState build() {
    ref.onDispose(() => _token?.cancel());
    return const InsightsSummaryState();
  }

  Future<void> generateWeeklySummary({
    required LocalLlmConfig config,
    required List<DiaryEntry> diaryEntries,
    required List<DiaryCard> diaryCards,
    required List<ThoughtRecord> thoughtRecords,
    required List<SkillSessionLog> skillLogs,
  }) async {
    _token?.cancel();
    final token = LlmCancellationToken();
    _token = token;

    state = state.copyWith(
      generating: true,
      clearSummary: true,
      clearError: true,
    );

    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final cutoffDateStr =
        '${cutoff.year.toString().padLeft(4, '0')}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';

    try {
      final result =
          await ref.read(localLlmServiceProvider).summarizeWeeklyPatterns(
                config: config,
                diaryEntries: diaryEntries
                    .where((e) => !e.entryDate.isBefore(cutoff))
                    .toList(),
                diaryCards: diaryCards
                    .where((c) => c.cardDate.compareTo(cutoffDateStr) >= 0)
                    .toList(),
                thoughtRecords: thoughtRecords
                    .where((t) => !t.createdAt.isBefore(cutoff))
                    .toList(),
                skillLogs: skillLogs
                    .where((l) => !l.completedAt.isBefore(cutoff))
                    .toList(),
                cancelToken: token,
                onPartial: (partial) {
                  if (!token.isCancelled) {
                    state = state.copyWith(summary: partial);
                  }
                },
              );
      if (!token.isCancelled) {
        state = state.copyWith(generating: false, summary: result);
      }
    } on LlmCancelledException {
      state = state.copyWith(generating: false);
    } on CrisisKeywordDetectedException {
      state = state.copyWith(
        generating: false,
        error:
            'It sounds like you might be going through a crisis. '
            'The local AI weekly summary is paused—please use SOS / 988 support instead.',
      );
    } on FormatException catch (e) {
      state = state.copyWith(generating: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        generating: false,
        error:
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)',
      );
    } finally {
      if (identical(_token, token)) {
        _token = null;
      }
    }
  }

  void cancel() {
    _token?.cancel();
    _token = null;
    state = state.copyWith(generating: false);
  }

  void dismiss() {
    state = state.copyWith(clearSummary: true, clearError: true);
  }
}

final insightsSummaryControllerProvider =
    NotifierProvider<InsightsSummaryController, InsightsSummaryState>(
  InsightsSummaryController.new,
);
