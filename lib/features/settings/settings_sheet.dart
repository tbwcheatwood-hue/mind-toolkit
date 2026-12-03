import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/llm/local_llm_service.dart';
import 'controllers/settings_controller.dart';
import 'widgets/backup_section.dart';
import 'widgets/local_llm_section.dart';
import 'widgets/security_section.dart';

Future<void> showSettingsSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => const _SettingsSheetBody(),
  );
}

class _SettingsSheetBody extends ConsumerStatefulWidget {
  const _SettingsSheetBody();

  @override
  ConsumerState<_SettingsSheetBody> createState() => _SettingsSheetBodyState();
}

class _SettingsSheetBodyState extends ConsumerState<_SettingsSheetBody> {
  bool _llmEnabled = false;
  LlmProviderType _provider = LlmProviderType.lmStudio;
  final _baseUrlCtrl = TextEditingController(text: 'http://127.0.0.1:1234/v1');
  final _modelCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initSheet();
  }

  Future<void> _initSheet() async {
    final controller = ref.read(settingsControllerProvider.notifier);
    await controller.loadAutoBackupConfig();

    final config = await ref.read(localLlmConfigProvider.future);
    if (!mounted) return;
    setState(() {
      _llmEnabled = config.enabled;
      _provider = config.provider;
      _baseUrlCtrl.text = config.baseUrl;
      _modelCtrl.text = config.model;
      _apiKeyCtrl.text = config.apiKey;
    });

    if (config.enabled) {
      await _testConnection(saveAfter: false, silentError: true);
    }
    if (!mounted) return;
    await controller.probeServers(_provider);
  }

  @override
  void dispose() {
    _baseUrlCtrl.dispose();
    _modelCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  LocalLlmConfig _currentDraftConfig() {
    final normalizedUrl = LocalLlmService.normalizeBaseUrl(
      _baseUrlCtrl.text,
      _provider,
    );
    return LocalLlmConfig(
      enabled: _llmEnabled,
      provider: _provider,
      baseUrl: normalizedUrl,
      model: _modelCtrl.text.trim(),
      apiKey: _apiKeyCtrl.text.trim(),
    );
  }

  Future<void> _saveLlmConfig({String? message}) async {
    final draft = _currentDraftConfig();
    _baseUrlCtrl.text = draft.baseUrl;
    await ref
        .read(settingsControllerProvider.notifier)
        .saveLlmConfig(draft, message: message);
  }

  Future<void> _selectProvider(LlmProviderType nextProvider) async {
    final switched = nextProvider != _provider;
    setState(() {
      _provider = nextProvider;
      if (nextProvider.defaultBaseUrl.isNotEmpty) {
        _baseUrlCtrl.text = nextProvider.defaultBaseUrl;
      }
      if (switched) {
        _modelCtrl.clear();
      }
    });
    if (switched) {
      ref.read(settingsControllerProvider.notifier).setDiscoveredModels(const []);
    }

    if (nextProvider != LlmProviderType.custom) {
      await _testConnection();
    } else {
      await _saveLlmConfig(
        message: 'Custom provider selected. Enter your base URL and test.',
      );
    }
  }

  Future<void> _testConnection({
    bool saveAfter = true,
    bool silentError = false,
  }) async {
    final draft = _currentDraftConfig();
    _baseUrlCtrl.text = draft.baseUrl;
    final resolvedModel = await ref
        .read(settingsControllerProvider.notifier)
        .testConnection(
          draft,
          saveAfter: saveAfter,
          silentError: silentError,
        );
    if (!mounted) return;
    if (resolvedModel != null && resolvedModel.isNotEmpty) {
      setState(() => _modelCtrl.text = resolvedModel);
    }
  }

  Future<String?> _promptImportPassphrase() async {
    final passCtrl = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Unlock Encrypted Backup'),
          content: TextField(
            controller: passCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Backup Passphrase',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, passCtrl.text),
              child: const Text('Decrypt & Import'),
            ),
          ],
        ),
      );
    } finally {
      passCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final state = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SecuritySection(),
            const Divider(height: 28),
            BackupSection(
              busy: state.busy,
              statusMessage: state.statusMessage,
              autoBackupConfig: state.autoBackupConfig,
              onExportEncrypted: controller.exportEncryptedBackup,
              onExportPlainJson: controller.exportPlainJsonBackup,
              onImportMerge: () => controller.importBackup(
                replaceExisting: false,
                onPassphraseNeeded: _promptImportPassphrase,
              ),
              onImportReplace: () => controller.importBackup(
                replaceExisting: true,
                onPassphraseNeeded: _promptImportPassphrase,
              ),
              onUpdateAutoBackup: controller.updateAutoBackup,
              onRunAutoBackupNow: controller.runAutoBackupNow,
            ),
            const Divider(height: 28),
            LocalLlmSection(
              llmEnabled: _llmEnabled,
              provider: _provider,
              baseUrlCtrl: _baseUrlCtrl,
              modelCtrl: _modelCtrl,
              apiKeyCtrl: _apiKeyCtrl,
              discoveredModels: state.discoveredModels,
              probeResults: state.probeResults,
              probing: state.probing,
              testingLlm: state.testingLlm,
              testingPrompt: state.testingPrompt,
              llmStatus: state.llmStatus,
              onToggleEnabled: (v) async {
                setState(() => _llmEnabled = v);
                await _saveLlmConfig(
                  message: v
                      ? 'Local LLM companion enabled.'
                      : 'Local LLM companion disabled.',
                );
                if (v && state.discoveredModels.isEmpty) {
                  await _testConnection(silentError: true);
                }
              },
              onProbeServers: () => controller.probeServers(_provider),
              onSelectProbe: (probe) async {
                setState(() {
                  _llmEnabled = true;
                  _provider = probe.provider;
                  _baseUrlCtrl.text = probe.baseUrl;
                  if (probe.models.isNotEmpty) {
                    _modelCtrl.text = probe.models.first.id;
                  } else {
                    _modelCtrl.clear();
                  }
                });
                controller.setDiscoveredModels(probe.models);
                await _saveLlmConfig(
                  message: probe.online
                      ? 'Switched to ${probe.provider.label} (${probe.models.length} model(s)).'
                      : 'Selected ${probe.provider.label}. Start the server and tap Test.',
                );
              },
              onSelectProvider: _selectProvider,
              onModelSelected: (selected) =>
                  setState(() => _modelCtrl.text = selected),
              onTestConnection: _testConnection,
              onTestPrompt: () => controller.testPrompt(_currentDraftConfig()),
              onSaveEndpoint: () => _saveLlmConfig(),
            ),
            const Divider(height: 28),
            const Text(
              'Wellness Notice: Mind Toolkit is a self-guided CBT/DBT skills and '
              'education app. It is not medical advice, diagnosis, or therapy. '
              'If you are in crisis, call or text 988 (US/Canada) or local emergency services.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
