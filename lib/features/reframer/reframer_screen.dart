import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';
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
  double _beforeDistress = 65;
  double _afterDistress = 35;
  String _searchQuery = '';

  @override
  void dispose() {
    _triggerCtrl.dispose();
    _thoughtCtrl.dispose();
    _reframeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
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
          intensityBefore: _beforeDistress.round(),
          intensityAfter: _afterDistress.round(),
        );

    if (!mounted) return;
    setState(() {
      _triggerCtrl.clear();
      _thoughtCtrl.clear();
      _reframeCtrl.clear();
      _selectedDistortions.clear();
      _beforeDistress = 65;
      _afterDistress = 35;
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Distress Before: ${_beforeDistress.round()}%'),
                          Slider(
                            value: _beforeDistress,
                            min: 0,
                            max: 100,
                            divisions: 20,
                            activeColor: AppColors.amber,
                            onChanged: (v) =>
                                setState(() => _beforeDistress = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Distress After: ${_afterDistress.round()}%'),
                          Slider(
                            value: _afterDistress,
                            min: 0,
                            max: 100,
                            divisions: 20,
                            activeColor: AppColors.sage,
                            onChanged: (v) =>
                                setState(() => _afterDistress = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
