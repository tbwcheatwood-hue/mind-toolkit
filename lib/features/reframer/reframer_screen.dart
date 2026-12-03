import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';
import '../../core/widgets/suds_widgets.dart';
import '../settings/settings_sheet.dart';
import 'controllers/reframer_controller.dart';
import 'widgets/distortion_picker.dart';
import 'widgets/llm_brainstorm_panel.dart';
import 'widgets/thought_record_history.dart';

class ReframerScreen extends ConsumerStatefulWidget {
  const ReframerScreen({super.key});

  @override
  ConsumerState<ReframerScreen> createState() => _ReframerScreenState();
}

class _ReframerScreenState extends ConsumerState<ReframerScreen> {
  final _triggerCtrl = TextEditingController();
  final _thoughtCtrl = TextEditingController();
  final _reframeCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  final Set<String> _selectedDistortions = {};
  bool _trackSuds = true;
  double _sudsBefore = 6;
  double _sudsAfter = 3;
  String _searchQuery = '';

  @override
  void dispose() {
    _triggerCtrl.dispose();
    _thoughtCtrl.dispose();
    _reframeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _suggestDistortionsWithLlm(LocalLlmConfig config) async {
    if (_triggerCtrl.text.trim().isEmpty || _thoughtCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a Trigger and Automatic Thought first to suggest distortions.',
          ),
        ),
      );
      return;
    }

    final suggested = await ref
        .read(reframerControllerProvider.notifier)
        .suggestDistortions(
          config: config,
          triggerSituation: _triggerCtrl.text.trim(),
          automaticThought: _thoughtCtrl.text.trim(),
        );
    if (!mounted || suggested == null) return;

    if (suggested.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No specific distortions suggested — pick any that fit.'),
        ),
      );
      return;
    }

    setState(() {
      _selectedDistortions.addAll(suggested);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Suggested: ${suggested.join(', ')}. Review and confirm chips.',
        ),
      ),
    );
  }

  Future<void> _brainstormWithLocalLlm(LocalLlmConfig config) async {
    if (_triggerCtrl.text.trim().isEmpty || _thoughtCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a Trigger and Automatic Thought first to brainstorm.'),
        ),
      );
      return;
    }

    await ref.read(reframerControllerProvider.notifier).brainstorm(
          config: config,
          triggerSituation: _triggerCtrl.text.trim(),
          automaticThought: _thoughtCtrl.text.trim(),
          distortions: _selectedDistortions.toList(),
        );
  }

  Future<void> _saveRecord() async {
    if (_triggerCtrl.text.trim().isEmpty ||
        _thoughtCtrl.text.trim().isEmpty ||
        _reframeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Fill in Trigger, Automatic Thought, and Balanced Alternative.'),
        ),
      );
      return;
    }

    await ref.read(reframerControllerProvider.notifier).saveRecord(
          triggerSituation: _triggerCtrl.text.trim(),
          automaticThought: _thoughtCtrl.text.trim(),
          distortions: _selectedDistortions.toList(),
          balancedAlternative: _reframeCtrl.text.trim(),
          sudsBefore: _trackSuds ? _sudsBefore.round() : null,
          sudsAfter: _trackSuds ? _sudsAfter.round() : null,
        );

    if (!mounted) return;
    setState(() {
      _triggerCtrl.clear();
      _thoughtCtrl.clear();
      _reframeCtrl.clear();
      _selectedDistortions.clear();
      _sudsBefore = 6;
      _sudsAfter = 3;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thought record saved locally.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(allThoughtRecordsProvider);
    final llmConfig =
        ref.watch(localLlmConfigProvider).asData?.value ?? const LocalLlmConfig();
    final brainstormState = ref.watch(reframerControllerProvider);
    final delta = _sudsAfter.round() - _sudsBefore.round();
    final deltaText = delta <= 0 ? '$delta' : '+$delta';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'CBT Thought Reframer',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Catch an automatic thought, spot the thinking trap, and write a realistic alternative.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. Trigger / Situation',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _triggerCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'What happened right before your mood shifted?',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  '2. Automatic Thought',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _thoughtCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText:
                        'What went through your mind? (e.g., "I completely blew it.")',
                  ),
                ),
                const SizedBox(height: 14),
                DistortionPicker(
                  selectedDistortions: _selectedDistortions,
                  llmEnabled: llmConfig.enabled,
                  suggesting: brainstormState.suggestingDistortions,
                  distortionError: brainstormState.distortionError,
                  onSuggestDistortions: () =>
                      _suggestDistortionsWithLlm(llmConfig),
                  onCancelSuggest: () => ref
                      .read(reframerControllerProvider.notifier)
                      .cancelDistortionSuggestion(),
                  onToggle: (key, selected) {
                    setState(() {
                      if (selected) {
                        _selectedDistortions.add(key);
                      } else {
                        _selectedDistortions.remove(key);
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                LlmBrainstormPanel(
                  llmConfig: llmConfig,
                  brainstormState: brainstormState,
                  onBrainstorm: () => _brainstormWithLocalLlm(llmConfig),
                  onCancelBrainstorm: () => ref
                      .read(reframerControllerProvider.notifier)
                      .cancelBrainstorm(),
                  onOpenSettings: () => showSettingsSheet(context, ref),
                  onDismiss: () => ref
                      .read(reframerControllerProvider.notifier)
                      .dismissSuggestion(),
                  onCopySuggestion: (suggestion) {
                    setState(() {
                      _reframeCtrl.text = suggestion;
                    });
                  },
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _reframeCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'What would you tell a friend in this exact spot? What are the actual facts?',
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Track Distress (SUDS 0–10)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _trackSuds
                        ? 'SUDS ${_sudsBefore.round()} → ${_sudsAfter.round()} ($deltaText)'
                        : 'Skipped (optional)',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  value: _trackSuds,
                  activeThumbColor: AppColors.copper,
                  onChanged: (v) => setState(() => _trackSuds = v),
                ),
                if (_trackSuds) ...[
                  Row(
                    children: [
                      Expanded(
                        child: SudsSliderRow(
                          label: 'SUDS Before',
                          value: _sudsBefore,
                          onChanged: (v) => setState(() => _sudsBefore = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SudsSliderRow(
                          label: 'SUDS After',
                          value: _sudsAfter,
                          onChanged: (v) => setState(() => _sudsAfter = v),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveRecord,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Thought Record'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Past Thought Records',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchCtrl,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search triggers, thoughts, or distortions...',
          ),
          onChanged: (v) =>
              setState(() => _searchQuery = v.trim().toLowerCase()),
        ),
        const SizedBox(height: 10),
        recordsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (records) => ThoughtRecordHistory(
            records: records,
            searchQuery: _searchQuery,
            onDelete: (id) =>
                ref.read(appDatabaseProvider).deleteThoughtRecord(id),
          ),
        ),
      ],
    );
  }
}
