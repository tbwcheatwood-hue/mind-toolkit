import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

String formatCardDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class DiaryCardController extends Notifier<void> {
  @override
  void build() {}

  Future<DiaryCard?> loadByDate(String cardDate) {
    return ref.read(appDatabaseProvider).getDiaryCardByDate(cardDate);
  }

  Future<int> saveCard({
    required String cardDate,
    required double sleepHours,
    required int anxiety,
    required int anger,
    required int sadness,
    required int shame,
    required int joy,
    required int urgeWithdraw,
    required int urgeAvoid,
    required int urgeRuminate,
    required int urgeSnap,
    required List<String> skillsPracticed,
    String? notes,
  }) {
    final trimmed = notes?.trim() ?? '';
    return ref.read(appDatabaseProvider).upsertDiaryCardByDate(
          DiaryCardsCompanion.insert(
            cardDate: cardDate,
            sleepHours: Value(sleepHours),
            anxiety: Value(anxiety),
            anger: Value(anger),
            sadness: Value(sadness),
            shame: Value(shame),
            joy: Value(joy),
            urgeWithdraw: Value(urgeWithdraw),
            urgeAvoid: Value(urgeAvoid),
            urgeRuminate: Value(urgeRuminate),
            urgeSnap: Value(urgeSnap),
            skillsPracticed: Value(skillsPracticed),
            notes: Value(trimmed.isEmpty ? null : trimmed),
          ),
        );
  }
}

final diaryCardControllerProvider =
    NotifierProvider<DiaryCardController, void>(DiaryCardController.new);
