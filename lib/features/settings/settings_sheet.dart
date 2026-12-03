import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/backup/json_export.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';

Future<void> showSettingsSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _SettingsSheetBody(ref: ref),
  );
}

class _SettingsSheetBody extends StatefulWidget {
  const _SettingsSheetBody({required this.ref});

  final WidgetRef ref;

  @override
  State<_SettingsSheetBody> createState() => _SettingsSheetBodyState();
}

class _SettingsSheetBodyState extends State<_SettingsSheetBody> {
  bool _busy = false;
  String? _statusMessage;

  bool _llmEnabled = false;
  LlmProviderType _provider = LlmProviderType.lmStudio;
  final _baseUrlCtrl = TextEditingController(text: 'http://127.0.0.1:1234/v1');
  final _modelCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();

  List<LocalLlmModel> _discoveredModels = [];
  List<LocalServerProbeResult> _probeResults = [];
  bool _probing = false;
  String? _llmStatus;
  bool _testingLlm = false;
  bool _testingPrompt = false;

  @override
  void initState() {
    super.initState();
    _loadLlmConfig();
    _probeServers();
  }

  Future<void> _loadLlmConfig() async {
    final config = await widget.ref.read(localLlmConfigProvider.future);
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
  }

  Future<void> _probeServers() async {
    setState(() => _probing = true);
    try {
      final results =
          await widget.ref.read(localLlmServiceProvider).probeLocalServers();
      if (!mounted) return;
      setState(() {
        _probeResults = results;
        if (_discoveredModels.isEmpty) {
          for (final r in results) {
            if (r.online && r.provider == _provider) {
              _discoveredModels = r.models;
              break;
            }
          }
        }
      });
    } finally {
      if (mounted) setState(() => _probing = false);
    }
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
    await widget.ref.read(localLlmConfigProvider.notifier).save(draft);
    if (!mounted) return;
    setState(() {
      _llmStatus = message ?? 'Local LLM settings saved.';
    });
  }

  Future<void> _selectProvider(LlmProviderType nextProvider) async {
    final switched = nextProvider != _provider;
    setState(() {
      _provider = nextProvider;
      if (nextProvider.defaultBaseUrl.isNotEmpty) {
        _baseUrlCtrl.text = nextProvider.defaultBaseUrl;
      }
      if (switched) {
        _discoveredModels = [];
        _modelCtrl.clear();
        _llmStatus = null;
      }
    });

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
    setState(() {
      _testingLlm = true;
      if (!silentError) _llmStatus = null;
    });
    try {
      final draft = _currentDraftConfig();
      _baseUrlCtrl.text = draft.baseUrl;
      final models = await widget.ref
          .read(localLlmServiceProvider)
          .fetchModelsDetailed(draft);
      if (!mounted) return;

      final currentModel = _modelCtrl.text.trim();
      final modelStillPresent =
          currentModel.isNotEmpty && models.any((m) => m.id == currentModel);
      if ((!modelStillPresent || currentModel.isEmpty) && models.isNotEmpty) {
        _modelCtrl.text = models.first.id;
      }

      final loadedCount = models.where((m) => m.isLoaded).length;
      final loadedHint = loadedCount > 0 ? ' ($loadedCount loaded)' : '';
      final statusMsg = models.isEmpty
          ? 'Connected to ${draft.provider.label}, but no models were returned.'
          : 'Connected to ${draft.provider.label}! Found ${models.length} model(s)$loadedHint.';

      setState(() {
        _discoveredModels = models;
        _llmStatus = statusMsg;
      });
      if (saveAfter) {
        await _saveLlmConfig(message: statusMsg);
      }
    } catch (e) {
      if (!mounted || silentError) return;
      setState(() {
        _discoveredModels = [];
        _llmStatus = 'Connection failed: $e';
      });
    } finally {
      if (mounted) setState(() => _testingLlm = false);
    }
  }

  Future<void> _testPrompt() async {
    setState(() {
      _testingPrompt = true;
      _llmStatus = 'Running live test prompt...';
    });
    final sw = Stopwatch()..start();
    try {
      final draft = _currentDraftConfig();
      final reply = await widget.ref
          .read(localLlmServiceProvider)
          .testCompletion(draft);
      sw.stop();
      if (!mounted) return;
      final modelLabel =
          draft.model.isNotEmpty ? draft.model : 'auto-selected model';
      final secs = (sw.elapsedMilliseconds / 1000).toStringAsFixed(1);
      setState(() {
        _llmStatus =
            'Live prompt OK ($secs s, $modelLabel): "$reply"';
      });
      await _saveLlmConfig(message: _llmStatus);
    } catch (e) {
      sw.stop();
      if (!mounted) return;
      setState(() {
        _llmStatus = 'Test prompt failed: $e';
      });
    } finally {
      if (mounted) setState(() => _testingPrompt = false);
    }
  }

  Future<void> _exportBackup() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final db = widget.ref.read(appDatabaseProvider);
      final saved = await BackupService(db).exportToJson();
      setState(() {
        _statusMessage =
            saved ? 'Backup exported successfully.' : 'Export canceled.';
      });
    } catch (e) {
      setState(() => _statusMessage = 'Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup({required bool replaceExisting}) async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final db = widget.ref.read(appDatabaseProvider);
      final count = await BackupService(db)
          .importFromJson(replaceExisting: replaceExisting);
      setState(() {
        _statusMessage = count == null
            ? 'Import canceled.'
            : 'Imported $count records successfully.';
      });
    } catch (e) {
      setState(() => _statusMessage = 'Import failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dropdownValue = _discoveredModels.any((m) => m.id == _modelCtrl.text)
        ? _modelCtrl.text
        : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Local Data & Privacy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'All entries stay on this device in a local SQLite database. '
              'Use JSON backups to transfer data between your PC and Android phone.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            if (_statusMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_statusMessage!),
              ),
              const SizedBox(height: 10),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.upload_file, color: AppColors.copper),
              title: const Text('Export Backup (.json)'),
              subtitle: const Text('Save Diary, Thought Records, and Safety Plan'),
              enabled: !_busy,
              onTap: _exportBackup,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.download_outlined, color: AppColors.sage),
              title: const Text('Import & Merge Backup (.json)'),
              subtitle: const Text('Add records from a backup without wiping current data'),
              enabled: !_busy,
              onTap: () => _importBackup(replaceExisting: false),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restore, color: AppColors.amber),
              title: const Text('Import & Replace All Data'),
              subtitle: const Text('Overwrite local database with a backup file'),
              enabled: !_busy,
              onTap: () => _importBackup(replaceExisting: true),
            ),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Local LLM Companion (Optional)'),
              subtitle: const Text(
                'Connect to LM Studio, Ollama, or llama-server (localhost or Tailscale) '
                'to brainstorm CBT reframes and 7-day Diary reflections. Off by default.',
              ),
              value: _llmEnabled,
              activeThumbColor: AppColors.copper,
              onChanged: (v) async {
                setState(() => _llmEnabled = v);
                await _saveLlmConfig(
                  message: v
                      ? 'Local LLM companion enabled.'
                      : 'Local LLM companion disabled.',
                );
                if (v && _discoveredModels.isEmpty) {
                  await _testConnection(silentError: true);
                }
              },
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Detected Local Servers',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                TextButton.icon(
                  onPressed: _probing ? null : _probeServers,
                  icon: _probing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 16),
                  label: const Text('Detect Local Servers'),
                ),
              ],
            ),
            if (_probeResults.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _probeResults.map((probe) {
                  final portLabel = probe.provider == LlmProviderType.lmStudio
                      ? ':1234'
                      : ':11434';
                  final statusText = probe.online
                      ? '${probe.provider.label} ($portLabel) • Online (${probe.models.length})'
                      : '${probe.provider.label} ($portLabel) • Offline';
                  return ActionChip(
                    avatar: Icon(
                      probe.online ? Icons.check_circle : Icons.cancel_outlined,
                      size: 16,
                      color:
                          probe.online ? AppColors.sage : AppColors.textMuted,
                    ),
                    label: Text(statusText),
                    onPressed: () async {
                      setState(() {
                        _llmEnabled = true;
                        _provider = probe.provider;
                        _baseUrlCtrl.text = probe.baseUrl;
                        _discoveredModels = probe.models;
                        if (probe.models.isNotEmpty) {
                          _modelCtrl.text = probe.models.first.id;
                        } else {
                          _modelCtrl.clear();
                        }
                      });
                      await _saveLlmConfig(
                        message: probe.online
                            ? 'Switched to ${probe.provider.label} (${probe.models.length} model(s)).'
                            : 'Selected ${probe.provider.label}. Start the server and tap Test.',
                      );
                    },
                  );
                }).toList(),
              ),
            if (_llmEnabled) ...[
              const SizedBox(height: 12),
              const Text(
                'Provider Preset',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LlmProviderType.values.map((preset) {
                  final portHint = switch (preset) {
                    LlmProviderType.lmStudio => 'LM Studio (:1234)',
                    LlmProviderType.ollama => 'Ollama (:11434)',
                    LlmProviderType.llamaServer => 'llama-server (:8080)',
                    LlmProviderType.custom => 'Custom',
                  };
                  return ChoiceChip(
                    label: Text(portHint),
                    selected: _provider == preset,
                    onSelected: (_) => _selectProvider(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _baseUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Server Base URL (auto-adds /v1 if omitted)',
                  hintText: 'http://127.0.0.1:1234/v1 or http://100.x.y.z:11434/v1',
                ),
              ),
              if (_discoveredModels.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: dropdownValue,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText:
                        'Select Discovered Model (${_discoveredModels.length})',
                  ),
                  menuMaxHeight: 320,
                  items: _discoveredModels.map((m) {
                    return DropdownMenuItem<String>(
                      value: m.id,
                      child: Row(
                        children: [
                          if (m.isLoaded) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sage.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Loaded',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.sage,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              m.subtitle.isNotEmpty
                                  ? '${m.id} (${m.subtitle})'
                                  : m.id,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (selected) {
                    if (selected == null) return;
                    setState(() => _modelCtrl.text = selected);
                  },
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _modelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Model ID (auto-filled on test, or type custom)',
                  hintText: 'e.g., qwen2.5-7b-instruct or llama3.1',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _apiKeyCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'API Key (leave blank for local servers)',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed:
                        (_testingLlm || _testingPrompt) ? null : _testConnection,
                    icon: _testingLlm
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: const Text('Test & Fetch Models'),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        (_testingLlm || _testingPrompt) ? null : _testPrompt,
                    icon: _testingPrompt
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bolt),
                    label: const Text('Test Prompt'),
                  ),
                  FilledButton(
                    onPressed: (_testingLlm || _testingPrompt)
                        ? null
                        : () => _saveLlmConfig(),
                    child: const Text('Save Endpoint'),
                  ),
                ],
              ),
              if (_llmStatus != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _llmStatus!,
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ),
              ],
            ],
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
