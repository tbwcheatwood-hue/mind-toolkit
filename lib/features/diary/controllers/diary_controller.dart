import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/llm/local_llm_service.dart';

class DiaryReflectionState {
  const DiaryReflectionState({
    this.reflecting = false,
    this.reflection,
    this.reflectionError,
  });

  final bool reflecting;
  final String? reflection;
  final String? reflectionError;

  DiaryReflectionState copyWith({
    bool? reflecting,
    String? reflection,
    bool clearReflection = false,
    String? reflectionError,
    bool clearError = false,
  }) {
    return DiaryReflectionState(
      reflecting: reflecting ?? this.reflecting,
      reflection: clearReflection ? null : (reflection ?? this.reflection),
      reflectionError:
          clearError ? null : (reflectionError ?? this.reflectionError),
    );
  }
}

class DiaryController extends Notifier<DiaryReflectionState> {
  @override
  DiaryReflectionState build() => const DiaryReflectionState();

  Future<void> saveEntry({
    required int anxiety,
    required int anger,
    required int sadness,
    required int calm,
    required List<String> skillsUsed,
    String? notes,
  }) async {
    final trimmed = notes?.trim() ?? '';
    await ref.read(appDatabaseProvider).insertDiaryEntry(
          DiaryEntriesCompanion.insert(
            anxiety: Value(anxiety),
            anger: Value(anger),
            sadness: Value(sadness),
            calm: Value(calm),
            skillsUsed: Value(skillsUsed),
            notes: Value(trimmed.isEmpty ? null : trimmed),
          ),
        );
  }

  Future<void> reflectOnTrends(
    LocalLlmConfig config,
    List<DiaryEntry> entries,
  ) async {
    state = state.copyWith(
      reflecting: true,
      clearReflection: true,
      clearError: true,
    );

    try {
      final result = await ref.read(localLlmServiceProvider).summarizeDiaryTrends(
            config: config,
            entries: entries,
          );
      state = state.copyWith(reflecting: false, reflection: result);
    } on CrisisKeywordDetectedException {
      state = state.copyWith(
        reflecting: false,
        reflectionError:
            'It sounds like you might be going through a crisis. '
            'The local AI reflection is paused—please use SOS / 988 support instead.',
      );
    } catch (e) {
      state = state.copyWith(
        reflecting: false,
        reflectionError:
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)',
      );
    }
  }

  void dismissReflection() {
    state = state.copyWith(clearReflection: true);
  }
}

final diaryControllerProvider =
    NotifierProvider<DiaryController, DiaryReflectionState>(
  DiaryController.new,
);
