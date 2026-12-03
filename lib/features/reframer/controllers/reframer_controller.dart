import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/llm/local_llm_service.dart';

const Map<String, String> cognitiveDistortions = {
  'Catastrophizing': 'Assuming the worst-case scenario is guaranteed to happen.',
  'All-or-Nothing':
      'Seeing situations in black-and-white extremes with no middle ground.',
  'Mind Reading': 'Assuming you know what others are thinking without evidence.',
  'Fortune Telling':
      'Predicting a negative outcome as if it is already an established fact.',
  'Emotional Reasoning':
      'Treating a strong feeling as proof that a negative thought is true.',
  'Should Statements':
      'Holding rigid rules ("should", "must") that fuel guilt or anger.',
  'Personalization': 'Blaming yourself for events outside your control.',
  'Mental Filtering':
      'Zooming in on one negative detail while ignoring all positives.',
  'Labeling':
      'Attaching a fixed global label to yourself or others after a mistake.',
  'Overgeneralization':
      'Turning a single setback into a permanent pattern ("always", "never").',
};

class ReframerBrainstormState {
  const ReframerBrainstormState({
    this.brainstorming = false,
    this.suggestion,
    this.error,
    this.suggestingDistortions = false,
    this.distortionError,
  });

  final bool brainstorming;
  final String? suggestion;
  final String? error;
  final bool suggestingDistortions;
  final String? distortionError;

  ReframerBrainstormState copyWith({
    bool? brainstorming,
    String? suggestion,
    bool clearSuggestion = false,
    String? error,
    bool clearError = false,
    bool? suggestingDistortions,
    String? distortionError,
    bool clearDistortionError = false,
  }) {
    return ReframerBrainstormState(
      brainstorming: brainstorming ?? this.brainstorming,
      suggestion: clearSuggestion ? null : (suggestion ?? this.suggestion),
      error: clearError ? null : (error ?? this.error),
      suggestingDistortions:
          suggestingDistortions ?? this.suggestingDistortions,
      distortionError: clearDistortionError
          ? null
          : (distortionError ?? this.distortionError),
    );
  }
}

class ReframerController extends Notifier<ReframerBrainstormState> {
  LlmCancellationToken? _brainstormToken;
  LlmCancellationToken? _distortionToken;

  @override
  ReframerBrainstormState build() {
    ref.onDispose(() {
      _brainstormToken?.cancel();
      _distortionToken?.cancel();
    });
    return const ReframerBrainstormState();
  }

  Future<void> brainstorm({
    required LocalLlmConfig config,
    required String triggerSituation,
    required String automaticThought,
    required List<String> distortions,
  }) async {
    _brainstormToken?.cancel();
    final token = LlmCancellationToken();
    _brainstormToken = token;

    state = state.copyWith(
      brainstorming: true,
      clearSuggestion: true,
      clearError: true,
    );

    try {
      final result = await ref.read(localLlmServiceProvider).brainstormReframe(
            config: config,
            triggerSituation: triggerSituation,
            automaticThought: automaticThought,
            distortions: distortions,
            cancelToken: token,
            onPartial: (partial) {
              if (!token.isCancelled) {
                state = state.copyWith(suggestion: partial);
              }
            },
          );
      if (!token.isCancelled) {
        state = state.copyWith(brainstorming: false, suggestion: result);
      }
    } on LlmCancelledException {
      state = state.copyWith(brainstorming: false);
    } on CrisisKeywordDetectedException {
      state = state.copyWith(
        brainstorming: false,
        error:
            'It sounds like you might be going through a crisis. '
            'The local AI brainstormer is paused—please use SOS / 988 support instead.',
      );
    } catch (e) {
      state = state.copyWith(
        brainstorming: false,
        error:
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)',
      );
    } finally {
      if (identical(_brainstormToken, token)) {
        _brainstormToken = null;
      }
    }
  }

  void cancelBrainstorm() {
    _brainstormToken?.cancel();
    _brainstormToken = null;
    state = state.copyWith(brainstorming: false);
  }

  Future<List<String>?> suggestDistortions({
    required LocalLlmConfig config,
    required String triggerSituation,
    required String automaticThought,
  }) async {
    _distortionToken?.cancel();
    final token = LlmCancellationToken();
    _distortionToken = token;

    state = state.copyWith(
      suggestingDistortions: true,
      clearDistortionError: true,
    );

    try {
      final suggestions =
          await ref.read(localLlmServiceProvider).suggestDistortions(
                config: config,
                triggerSituation: triggerSituation,
                automaticThought: automaticThought,
                allowedDistortions: cognitiveDistortions.keys.toList(),
                cancelToken: token,
              );
      state = state.copyWith(suggestingDistortions: false);
      return suggestions;
    } on LlmCancelledException {
      state = state.copyWith(suggestingDistortions: false);
      return null;
    } on CrisisKeywordDetectedException {
      state = state.copyWith(
        suggestingDistortions: false,
        distortionError:
            'It sounds like you might be going through a crisis. '
            'The local AI distortion tagger is paused—please use SOS / 988 support instead.',
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        suggestingDistortions: false,
        distortionError:
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)',
      );
      return null;
    } finally {
      if (identical(_distortionToken, token)) {
        _distortionToken = null;
      }
    }
  }

  void cancelDistortionSuggestion() {
    _distortionToken?.cancel();
    _distortionToken = null;
    state = state.copyWith(suggestingDistortions: false);
  }

  Future<void> saveRecord({
    required String triggerSituation,
    required String automaticThought,
    required List<String> distortions,
    required String balancedAlternative,
    int? sudsBefore,
    int? sudsAfter,
  }) async {
    await ref.read(appDatabaseProvider).insertThoughtRecord(
          ThoughtRecordsCompanion.insert(
            triggerSituation: triggerSituation,
            automaticThought: automaticThought,
            distortions: Value(distortions),
            balancedAlternative: balancedAlternative,
            sudsBefore: Value(sudsBefore),
            sudsAfter: Value(sudsAfter),
            intensityBefore: Value(sudsBefore != null ? sudsBefore * 10 : null),
            intensityAfter: Value(sudsAfter != null ? sudsAfter * 10 : null),
          ),
        );
    clear();
  }

  void dismissSuggestion() {
    state = state.copyWith(clearSuggestion: true);
  }

  void clear() {
    _brainstormToken?.cancel();
    _distortionToken?.cancel();
    state = const ReframerBrainstormState();
  }
}

final reframerControllerProvider =
    NotifierProvider<ReframerController, ReframerBrainstormState>(
  ReframerController.new,
);
