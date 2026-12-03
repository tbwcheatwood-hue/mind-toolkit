import 'dart:async';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS / Grounding Mode'),
        backgroundColor: AppColors.surface,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Breathe'), icon: Icon(Icons.air)),
                ButtonSegment(value: 1, label: Text('5-4-3-2-1'), icon: Icon(Icons.spa)),
                ButtonSegment(value: 2, label: Text('TIPP & 988'), icon: Icon(Icons.shield)),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (s) => setState(() => _tabIndex = s.first),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: const [
                _BreathingTab(),
                _GroundingTab(),
                _TippAndCrisisTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _BreathPattern { box, fourSevenEight }

class _BreathingTab extends StatefulWidget {
  const _BreathingTab();

  @override
  State<_BreathingTab> createState() => _BreathingTabState();
}

class _BreathingTabState extends State<_BreathingTab> {
  _BreathPattern _pattern = _BreathPattern.box;
  bool _running = false;
  int _phaseIndex = 0;
  int _secondsLeft = 4;
  Timer? _timer;

  List<(String, int, double)> get _phases => _pattern == _BreathPattern.box
      ? const [
          ('Inhale', 4, 1.0),
          ('Hold', 4, 1.0),
          ('Exhale', 4, 0.55),
          ('Hold', 4, 0.55),
        ]
      : const [
          ('Inhale', 4, 1.0),
          ('Hold', 7, 1.0),
          ('Exhale Slowly', 8, 0.55),
        ];

  void _toggle() {
    if (_running) {
      _stop();
    } else {
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _phaseIndex = 0;
      _secondsLeft = _phases.first.$2;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          _secondsLeft = _phases[_phaseIndex].$2;
        }
      });
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _phaseIndex = 0;
      _secondsLeft = _phases.first.$2;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _phases[_phaseIndex];
    final targetScale = _running ? current.$3 : 0.65;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Box (4-4-4-4)'),
                  selected: _pattern == _BreathPattern.box,
                  onSelected: (_) {
                    _stop();
                    setState(() => _pattern = _BreathPattern.box);
                  },
                ),
                ChoiceChip(
                  label: const Text('4-7-8 Calm'),
                  selected: _pattern == _BreathPattern.fourSevenEight,
                  onSelected: (_) {
                    _stop();
                    setState(() => _pattern = _BreathPattern.fourSevenEight);
                  },
                ),
              ],
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 240,
              height: 240,
              child: Center(
                child: AnimatedScale(
                  scale: targetScale,
                  duration: Duration(seconds: _running ? current.$2 : 1),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.sage.withValues(alpha: 0.22),
                      border: Border.all(color: AppColors.sage, width: 3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _running ? current.$1 : 'Ready',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _running ? '$_secondsLeft' : 'Tap Start',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(color: AppColors.copper),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_running ? Icons.stop : Icons.play_arrow),
              label: Text(_running ? 'Stop' : 'Start Paced Breathing'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroundingTab extends StatefulWidget {
  const _GroundingTab();

  @override
  State<_GroundingTab> createState() => _GroundingTabState();
}

class _GroundingTabState extends State<_GroundingTab> {
  static const _steps = [
    (5, 'Things you can SEE', 'Look around and name 5 specific details (colors, shapes, light).'),
    (4, 'Things you can FEEL', 'Notice physical contact: feet on floor, fabric, air temperature.'),
    (3, 'Things you can HEAR', 'Listen for background hums, distant traffic, or your own breath.'),
    (2, 'Things you can SMELL', 'Notice subtle scents around you, or recall two favorite smells.'),
    (1, 'Thing you can TASTE', 'Take a sip of water or notice the current taste in your mouth.'),
  ];

  final Set<int> _completed = {};

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / _steps.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: AppColors.sage,
          backgroundColor: AppColors.surfaceHigh,
        ),
        const SizedBox(height: 16),
        ...List.generate(_steps.length, (i) {
          final step = _steps[i];
          final checked = _completed.contains(i);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: checked,
              activeColor: AppColors.sage,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _completed.add(i);
                  } else {
                    _completed.remove(i);
                  }
                });
              },
              secondary: CircleAvatar(
                backgroundColor: AppColors.copper.withValues(alpha: 0.2),
                foregroundColor: AppColors.copper,
                child: Text('${step.$1}'),
              ),
              title: Text(step.$2),
              subtitle: Text(
                step.$3,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(_completed.clear),
            icon: const Icon(Icons.refresh),
            label: const Text('Reset Checklist'),
          ),
        ),
      ],
    );
  }
}

class _TippAndCrisisTab extends ConsumerWidget {
  const _TippAndCrisisTab();

  static const _tippCards = [
    ('T — Temperature', 'Splash ice-cold water on your face or hold an ice pack across your eyes/cheeks for 30 seconds to trigger the mammalian dive reflex.'),
    ('I — Intense Exercise', 'Burn off acute adrenaline with 60 seconds of jumping jacks, brisk stairs, or push-ups.'),
    ('P — Paced Breathing', 'Make your exhale longer than your inhale (e.g., 4 seconds in, 6–8 seconds out) to downshift heart rate.'),
    ('P — Paired Muscle Relaxation', 'Tense one muscle group hard for 5 seconds as you inhale, then release completely on the exhale.'),
  ];

  Future<void> _launch(Uri uri, BuildContext context) async {
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.toString()} on this device.')),
      );
    }
  }

  Future<void> _addSafetyItem(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    String category = 'coping_strategy';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Add Safety Plan Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'warning_sign', child: Text('Warning Sign')),
                  DropdownMenuItem(value: 'coping_strategy', child: Text('Coping Strategy')),
                  DropdownMenuItem(value: 'contact', child: Text('Trusted Contact')),
                  DropdownMenuItem(value: 'safe_place', child: Text('Safe Place')),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => category = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title (e.g., Call Alex)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsCtrl,
                decoration: const InputDecoration(labelText: 'Details / Phone (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await ref.read(appDatabaseProvider).upsertSafetyPlanItem(
            SafetyPlanItemsCompanion.insert(
              category: category,
              title: titleCtrl.text.trim(),
              details: Value(
                detailsCtrl.text.trim().isEmpty ? null : detailsCtrl.text.trim(),
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safetyPlanAsync = ref.watch(allSafetyPlanItemsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.sosRed.withValues(alpha: 0.16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.sosRed),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Immediate Crisis Support (US & Canada)',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Free, confidential 24/7 support via the 988 Suicide & Crisis Lifeline.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sosRed,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _launch(Uri.parse('tel:988'), context),
                      icon: const Icon(Icons.phone),
                      label: const Text('Call 988'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _launch(Uri.parse('sms:988'), context),
                      icon: const Icon(Icons.sms),
                      label: const Text('Text 988'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _launch(Uri.parse('https://988lifeline.org'), context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('988 Chat'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'DBT TIPP Skills (Fast Body Reset)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ..._tippCards.map(
          (c) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(c.$2, style: const TextStyle(color: AppColors.textMuted)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Local Safety Plan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton.icon(
              onPressed: () => _addSafetyItem(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            ),
          ],
        ),
        safetyPlanAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (items) {
            if (items.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No personal safety plan items yet. Add trusted contacts, warning signs, or go-to coping strategies.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              );
            }
            return Column(
              children: items
                  .map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(item.title),
                        subtitle: Text(
                          '${item.category.replaceAll('_', ' ').toUpperCase()}'
                          '${item.details != null ? ' • ${item.details}' : ''}',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => ref
                              .read(appDatabaseProvider)
                              .deleteSafetyPlanItem(item.id),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
