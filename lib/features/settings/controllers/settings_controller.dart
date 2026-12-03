import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/backup/auto_backup_service.dart';
import '../../../core/backup/json_export.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/llm/local_llm_service.dart';

class SettingsState {
  const SettingsState({
    this.busy = false,
    this.statusMessage,
    this.discoveredModels = const [],
    this.probeResults = const [],
    this.probing = false,
    this.llmStatus,
    this.testingLlm = false,
    this.testingPrompt = false,
    this.autoBackupConfig = const AutoBackupConfig(),
  });

  final bool busy;
  final String? statusMessage;
  final List<LocalLlmModel> discoveredModels;
  final List<LocalServerProbeResult> probeResults;
  final bool probing;
  final String? llmStatus;
  final bool testingLlm;
  final bool testingPrompt;
  final AutoBackupConfig autoBackupConfig;

  SettingsState copyWith({
    bool? busy,
    String? statusMessage,
    bool clearStatusMessage = false,
    List<LocalLlmModel>? discoveredModels,
    List<LocalServerProbeResult>? probeResults,
    bool? probing,
    String? llmStatus,
    bool clearLlmStatus = false,
    bool? testingLlm,
    bool? testingPrompt,
    AutoBackupConfig? autoBackupConfig,
  }) {
    return SettingsState(
      busy: busy ?? this.busy,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      discoveredModels: discoveredModels ?? this.discoveredModels,
      probeResults: probeResults ?? this.probeResults,
      probing: probing ?? this.probing,
      llmStatus: clearLlmStatus ? null : (llmStatus ?? this.llmStatus),
      testingLlm: testingLlm ?? this.testingLlm,
      testingPrompt: testingPrompt ?? this.testingPrompt,
      autoBackupConfig: autoBackupConfig ?? this.autoBackupConfig,
    );
  }
}

class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  AutoBackupService _autoBackupService() => AutoBackupService(
        db: ref.read(appDatabaseProvider),
        secretStore: ref.read(secretStoreProvider),
      );

  Future<void> loadAutoBackupConfig() async {
    final config = await _autoBackupService().loadConfig();
    state = state.copyWith(autoBackupConfig: config);
  }

  Future<void> probeServers(LlmProviderType currentProvider) async {
    state = state.copyWith(probing: true);
    try {
      final results =
          await ref.read(localLlmServiceProvider).probeLocalServers();
      var models = state.discoveredModels;
      if (models.isEmpty) {
        for (final r in results) {
          if (r.online && r.provider == currentProvider) {
            models = r.models;
            break;
          }
        }
      }
      state = state.copyWith(
        probing: false,
        probeResults: results,
        discoveredModels: models,
      );
    } catch (_) {
      state = state.copyWith(probing: false);
    }
  }

  void setDiscoveredModels(List<LocalLlmModel> models, {String? llmStatus}) {
    state = state.copyWith(
      discoveredModels: models,
      llmStatus: llmStatus,
      clearLlmStatus: llmStatus == null,
    );
  }

  Future<void> saveLlmConfig(
    LocalLlmConfig config, {
    String? message,
  }) async {
    await ref.read(localLlmConfigProvider.notifier).save(config);
    state = state.copyWith(
      llmStatus: message ?? 'Local LLM settings saved.',
    );
  }

  /// Tests connection to [draft], fetches models, and returns the resolved
  /// model ID to display in the UI if auto-selected.
  Future<String?> testConnection(
    LocalLlmConfig draft, {
    bool saveAfter = true,
    bool silentError = false,
  }) async {
    state = state.copyWith(
      testingLlm: true,
      clearLlmStatus: !silentError,
    );
    try {
      final models = await ref
          .read(localLlmServiceProvider)
          .fetchModelsDetailed(draft);
      final currentModel = draft.model.trim();
      final modelStillPresent =
          currentModel.isNotEmpty && models.any((m) => m.id == currentModel);
      final resolvedModel =
          (!modelStillPresent || currentModel.isEmpty) && models.isNotEmpty
              ? models.first.id
              : currentModel;

      final loadedCount = models.where((m) => m.isLoaded).length;
      final loadedHint = loadedCount > 0 ? ' ($loadedCount loaded)' : '';
      final statusMsg = models.isEmpty
          ? 'Connected to ${draft.provider.label}, but no models were returned.'
          : 'Connected to ${draft.provider.label}! Found ${models.length} model(s)$loadedHint.';

      state = state.copyWith(
        testingLlm: false,
        discoveredModels: models,
        llmStatus: statusMsg,
      );
      if (saveAfter) {
        await saveLlmConfig(
          draft.copyWith(model: resolvedModel),
          message: statusMsg,
        );
      }
      return resolvedModel;
    } catch (e) {
      if (silentError) {
        state = state.copyWith(testingLlm: false);
      } else {
        state = state.copyWith(
          testingLlm: false,
          discoveredModels: const [],
          llmStatus: 'Connection failed: $e',
        );
      }
      return null;
    }
  }

  Future<void> testPrompt(LocalLlmConfig draft) async {
    state = state.copyWith(
      testingPrompt: true,
      llmStatus: 'Running live test prompt...',
    );
    final sw = Stopwatch()..start();
    try {
      final reply =
          await ref.read(localLlmServiceProvider).testCompletion(draft);
      sw.stop();
      final modelLabel =
          draft.model.isNotEmpty ? draft.model : 'auto-selected model';
      final secs = (sw.elapsedMilliseconds / 1000).toStringAsFixed(1);
      final statusMsg = 'Live prompt OK ($secs s, $modelLabel): "$reply"';
      state = state.copyWith(testingPrompt: false, llmStatus: statusMsg);
      await saveLlmConfig(draft, message: statusMsg);
    } catch (e) {
      sw.stop();
      state = state.copyWith(
        testingPrompt: false,
        llmStatus: 'Test prompt failed: $e',
      );
    }
  }

  Future<void> exportEncryptedBackup(String passphrase) async {
    state = state.copyWith(busy: true, clearStatusMessage: true);
    try {
      final db = ref.read(appDatabaseProvider);
      final saved = await BackupService(db).exportEncryptedBackup(passphrase);
      state = state.copyWith(
        busy: false,
        statusMessage: saved
            ? 'Encrypted backup (.mtbackup) exported successfully.'
            : 'Export canceled.',
      );
    } catch (e) {
      state = state.copyWith(
        busy: false,
        statusMessage: 'Encrypted export failed: $e',
      );
    }
  }

  Future<void> exportPlainJsonBackup() async {
    state = state.copyWith(busy: true, clearStatusMessage: true);
    try {
      final db = ref.read(appDatabaseProvider);
      final saved = await BackupService(db).exportToJson();
      state = state.copyWith(
        busy: false,
        statusMessage: saved
            ? 'Plain JSON backup exported (unencrypted).'
            : 'Export canceled.',
      );
    } catch (e) {
      state = state.copyWith(
        busy: false,
        statusMessage: 'Export failed: $e',
      );
    }
  }

  Future<void> importBackup({
    required bool replaceExisting,
    required Future<String?> Function() onPassphraseNeeded,
  }) async {
    state = state.copyWith(busy: true, clearStatusMessage: true);
    try {
      final db = ref.read(appDatabaseProvider);
      final summary = await BackupService(db).importBackupFile(
        replaceExisting: replaceExisting,
        onPassphraseNeeded: onPassphraseNeeded,
      );
      if (summary == null) {
        state = state.copyWith(
          busy: false,
          statusMessage: 'Import canceled.',
        );
        return;
      }

      final msg = replaceExisting
          ? 'Replaced local database with ${summary.inserted} record(s).'
          : 'Merge complete: ${summary.inserted} added, '
              '${summary.updated} updated, ${summary.skipped} unchanged.';
      state = state.copyWith(busy: false, statusMessage: msg);
    } catch (e) {
      state = state.copyWith(
        busy: false,
        statusMessage: 'Import failed: $e',
      );
    }
  }

  Future<void> updateAutoBackup({
    required bool enabled,
    required String directoryPath,
    required int keepCount,
    String? passphrase,
    bool clearPassphrase = false,
  }) async {
    final service = _autoBackupService();
    await service.saveConfig(
      enabled: enabled,
      directoryPath: directoryPath,
      keepCount: keepCount,
      passphrase: passphrase,
      clearPassphrase: clearPassphrase,
    );
    final updated = await service.loadConfig();
    state = state.copyWith(
      autoBackupConfig: updated,
      statusMessage: 'Auto-backup settings saved.',
    );
  }

  Future<void> runAutoBackupNow() async {
    final config = state.autoBackupConfig;
    if (config.directoryPath.isEmpty) {
      state = state.copyWith(
        statusMessage: 'Choose an auto-backup folder first.',
      );
      return;
    }

    state = state.copyWith(busy: true, clearStatusMessage: true);
    try {
      final service = _autoBackupService();
      final secret = await ref
          .read(secretStoreProvider)
          .read('mind_toolkit_auto_backup_passphrase')
          .catchError((_) => null);
      final file = await service.runAutoBackup(
        targetDir: Directory(config.directoryPath),
        keepCount: config.keepCount,
        passphrase: secret,
      );
      final updated = await service.loadConfig();
      state = state.copyWith(
        busy: false,
        autoBackupConfig: updated,
        statusMessage: 'Auto-backup written: ${file.uri.pathSegments.last}',
      );
    } catch (e) {
      state = state.copyWith(
        busy: false,
        statusMessage: 'Auto-backup failed: $e',
      );
    }
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(
  SettingsController.new,
);
