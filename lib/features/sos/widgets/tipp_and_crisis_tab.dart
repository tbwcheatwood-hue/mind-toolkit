import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

class TippAndCrisisTab extends ConsumerWidget {
  const TippAndCrisisTab({super.key});

  static const _tippCards = [
    (
      'T — Temperature',
      'Splash ice-cold water on your face or hold an ice pack across your eyes/cheeks for 30 seconds to trigger the mammalian dive reflex.',
    ),
    (
      'I — Intense Exercise',
      'Burn off acute adrenaline with 60 seconds of jumping jacks, brisk stairs, or push-ups.',
    ),
    (
      'P — Paced Breathing',
      'Make your exhale longer than your inhale (e.g., 4 seconds in, 6–8 seconds out) to downshift heart rate.',
    ),
    (
      'P — Paired Muscle Relaxation',
      'Tense one muscle group hard for 5 seconds as you inhale, then release completely on the exhale.',
    ),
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

    try {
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
                    DropdownMenuItem(
                      value: 'warning_sign',
                      child: Text('Warning Sign'),
                    ),
                    DropdownMenuItem(
                      value: 'coping_strategy',
                      child: Text('Coping Strategy'),
                    ),
                    DropdownMenuItem(
                      value: 'contact',
                      child: Text('Trusted Contact'),
                    ),
                    DropdownMenuItem(
                      value: 'safe_place',
                      child: Text('Safe Place'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Title (e.g., Call Alex)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: detailsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Details / Phone (optional)',
                  ),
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
                  detailsCtrl.text.trim().isEmpty
                      ? null
                      : detailsCtrl.text.trim(),
                ),
              ),
            );
      }
    } finally {
      titleCtrl.dispose();
      detailsCtrl.dispose();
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
                child: Text(
                  c.$2,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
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
