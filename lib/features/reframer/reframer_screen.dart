import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/llm/local_llm_service.dart';
import '../settings/settings_sheet.dart';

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

  bool _brainstorming = false;
  String? _llmSuggestion;
  String? _llmError;

  static const Map<String, String> _distortions = {
    'Catastrophizing': 'Assuming the worst-case scenario is guaranteed to happen.',
    'All-or-Nothing': 'Seeing situations in black-and-white extremes with no middle ground.',
    'Mind Reading': 'Assuming you know what others are thinking without evidence.',
    'Fortune Telling': 'Predicting a negative outcome as if it is already an established fact.',
    'Emotional Reasoning': 'Treating a strong feeling as proof that a negative thought is true.',
    'Should Statements': 'Holding rigid rules ("should", "must") that fuel guilt or anger.',
    'Personalization': 'Blaming yourself for events outside your control.',
    'Mental Filtering': 'Zooming in on one negative detail while ignoring all positives.',
    'Labeling': 'Attaching a fixed global label to yourself or others after a mistake.',
    'Overgeneralization': 'Turning a single setback into a permanent pattern ("always", "never").',
  };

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

    setState(() {
      _brainstorming = true;
      _llmError = null;
      _llmSuggestion = null;
    });

    try {
      final result = await ref.read(localLlmServiceProvider).brainstormReframe(
            config: config,
            triggerSituation: _triggerCtrl.text.trim(),
            automaticThought: _thoughtCtrl.text.trim(),
            distortions: _selectedDistortions.toList(),
          );
      if (!mounted) return;
      setState(() => _llmSuggestion = result);
    } on CrisisKeywordDetectedException {
      if (!mounted) return;
      setState(() {
        _llmError =
            'It sounds like you might be going through a crisis. '
            'The local AI brainstormer is paused—please use SOS / 988 support instead.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _llmError =
            'Could not reach local LLM (${config.baseUrl}). Check that your server is running. ($e)';
      });
    } finally {
      if (mounted) setState(() => _brainstorming = false);
    }
  }

  Future<void> _saveRecord() async {
    if (_triggerCtrl.text.trim().isEmpty ||
        _thoughtCtrl.text.trim().isEmpty ||
        _reframeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fill in Trigger, Automatic Thought, and Balanced Alternative.'),
        ),
      );
      return;
    }

    await ref.read(appDatabaseProvider).insertThoughtRecord(
          ThoughtRecordsCompanion.insert(
            triggerSituation: _triggerCtrl.text.trim(),
            automaticThought: _thoughtCtrl.text.trim(),
            distortions: Value(_selectedDistortions.toList()),
            balancedAlternative: _reframeCtrl.text.trim(),
            intensityBefore: Value(_beforeDistress.round()),
            intensityAfter: Value(_afterDistress.round()),
          ),
        );

    if (!mounted) return;
    setState(() {
      _triggerCtrl.clear();
      _thoughtCtrl.clear();
      _reframeCtrl.clear();
      _selectedDistortions.clear();
      _beforeDistress = 65;
      _afterDistress = 35;
      _llmSuggestion = null;
      _llmError = null;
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
                const Text('1. Trigger / Situation',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _triggerCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'What happened right before your mood shifted?',
                  ),
                ),
                const SizedBox(height: 14),
                const Text('2. Automatic Thought',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _thoughtCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'What went through your mind? (e.g., "I completely blew it.")',
                  ),
                ),
                const SizedBox(height: 14),
                const Text('3. Spot the Cognitive Distortion(s)',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _distortions.entries.map((entry) {
                    final selected = _selectedDistortions.contains(entry.key);
                    return Tooltip(
                      message: entry.value,
                      child: FilterChip(
                        label: Text(entry.key),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedDistortions.add(entry.key);
                            } else {
                              _selectedDistortions.remove(entry.key);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedDistortions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _selectedDistortions
                          .map((d) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '$d: ${_distortions[d]}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Flexible(
                      child: Text(
                        '4. Balanced Alternative Thought',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (llmConfig.enabled)
                      Flexible(
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [
                            Text(
                              llmConfig.model.isNotEmpty
                                  ? '${llmConfig.provider.label} · ${llmConfig.model}'
                                  : '${llmConfig.provider.label} · Auto',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _brainstorming
                                  ? null
                                  : () => _brainstormWithLocalLlm(llmConfig),
                              icon: _brainstorming
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.auto_awesome, size: 16),
                              label: Text(
                                _brainstorming ? 'Thinking...' : 'Brainstorm',
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => showSettingsSheet(context, ref),
                        icon: const Icon(Icons.tune, size: 16),
                        label: const Text('Enable Local LLM'),
                      ),
                  ],
                ),
                if (_llmError != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.sosRed.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.sosRed.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_llmError!, style: const TextStyle(fontSize: 13)),
                        if (_llmError!.contains('988')) ...[
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.sosRed,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => context.push('/sos'),
                            icon: const Icon(Icons.emergency_outlined, size: 16),
                            label: const Text('Open SOS & 988 Support'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (_llmSuggestion != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.lavender.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Local LLM Brainstorm (Edit to make it yours — not therapy):',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.lavender,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(_llmSuggestion!),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => setState(() => _llmSuggestion = null),
                              child: const Text('Dismiss'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonal(
                              onPressed: () {
                                setState(() {
                                  _reframeCtrl.text = _llmSuggestion!;
                                });
                              },
                              child: const Text('Copy to Field'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
                            onChanged: (v) => setState(() => _beforeDistress = v),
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
                            onChanged: (v) => setState(() => _afterDistress = v),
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
          onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
        ),
        const SizedBox(height: 10),
        recordsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (records) {
            final filtered = records.where((r) {
              if (_searchQuery.isEmpty) return true;
              return r.triggerSituation.toLowerCase().contains(_searchQuery) ||
                  r.automaticThought.toLowerCase().contains(_searchQuery) ||
                  r.balancedAlternative.toLowerCase().contains(_searchQuery) ||
                  r.distortions.any((d) => d.toLowerCase().contains(_searchQuery));
            }).toList();

            if (filtered.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No matching thought records yet.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              );
            }

            return Column(
              children: filtered.map((r) {
                final dateStr =
                    '${r.createdAt.month}/${r.createdAt.day}/${r.createdAt.year}';
                final intensityTag =
                    (r.intensityBefore != null && r.intensityAfter != null)
                        ? ' • ${r.intensityBefore}% → ${r.intensityAfter}%'
                        : '';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    title: Text(
                      r.triggerSituation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '$dateStr$intensityTag',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => ref
                          .read(appDatabaseProvider)
                          .deleteThoughtRecord(r.id),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Automatic Thought:',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(r.automaticThought,
                          style: const TextStyle(color: AppColors.textMuted)),
                      if (r.distortions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: r.distortions
                              .map((d) => Chip(
                                    label: Text(d,
                                        style: const TextStyle(fontSize: 12)),
                                    visualDensity: VisualDensity.compact,
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 8),
                      const Text('Balanced Alternative:',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.sage)),
                      Text(r.balancedAlternative),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
