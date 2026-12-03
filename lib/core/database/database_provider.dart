import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../security/biometric_service.dart';
import '../security/secret_store.dart';
import 'app_database.dart';

final secretStoreProvider = Provider<KeyValueSecretStore>(
  (_) => FlutterSecureSecretStore(),
);

final biometricServiceProvider = Provider<BiometricService>(
  (_) => LocalAuthBiometricService(),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final recentDiaryEntriesProvider = StreamProvider<List<DiaryEntry>>((ref) {
  return ref.watch(appDatabaseProvider).watchRecentDiaryEntries(days: 7);
});

final allDiaryEntriesProvider = StreamProvider<List<DiaryEntry>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllDiaryEntries();
});

final allThoughtRecordsProvider = StreamProvider<List<ThoughtRecord>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllThoughtRecords();
});

final allSafetyPlanItemsProvider = StreamProvider<List<SafetyPlanItem>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllSafetyPlanItems();
});

final allSkillSessionLogsProvider =
    StreamProvider<List<SkillSessionLog>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllSkillSessionLogs();
});

final allDiaryCardsProvider = StreamProvider<List<DiaryCard>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllDiaryCards();
});

final allCustomSkillsProvider = StreamProvider<List<CustomSkill>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllCustomSkills();
});

final pinnedSkillsProvider = StreamProvider<List<PinnedSkill>>((ref) {
  return ref.watch(appDatabaseProvider).watchPinnedSkills();
});
