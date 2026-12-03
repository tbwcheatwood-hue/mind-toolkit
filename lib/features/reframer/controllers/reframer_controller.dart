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
  });

  final bool brainstorming;
  final String? suggestion;
  final String? error;

  ReframerBrainstormState copyWith({
    bool? brainstorming,
    String? suggestion,
    bool clearSuggestion = false,
    String? error,
    bool clearError = false,
  }) {
    return ReframerBrainstormState(
      brainstorming: brainstorming ?? this.brainstorming,
      suggestion: clearSuggestion ? null : (suggestion ?? this.suggestion),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ReframerController extends Notifier<ReframerBrainstormState> {
  @override
  ReframerBrainstormState build() => const ReframerBrainstormState();

  Future<void> brainstorm({
    required LocalLlmConfig config,
    required String triggerSituation,
    required String automaticThought,
    required List<String> distortions,
  }) async {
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
          );
      state = state.copyWith(brainstorming: false, suggestion: result);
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
    }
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
    state = const ReframerBrainstormState();
  }
}

final reframerControllerProvider =
    NotifierProvider<ReframerController, ReframerBrainstormState>(
  ReframerController.new,
);
