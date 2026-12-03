import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../models/skill_card.dart';

Future<void> showCustomSkillDialog(
  BuildContext context, {
  required AppDatabase db,
  SkillCardItem? existing,
}) async {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final summaryCtrl = TextEditingController(text: existing?.summary ?? '');
  final whenCtrl = TextEditingController(text: existing?.whenToUse ?? '');
  final stepsCtrl = TextEditingController(
    text: existing != null ? existing.steps.join('\n') : '',
  );

  const categories = [
    'Custom',
    'DBT Distress Tolerance',
    'DBT Interpersonal',
    'CBT Core',
    'Psychoeducation',
  ];
  var category = existing != null && categories.contains(existing.category)
      ? existing.category
      : 'Custom';
  String? error;

  try {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'New Custom Skill Card' : 'Edit Custom Skill',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Skill Title',
                    hintText: 'e.g., Cold Walk Reset',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: summaryCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Short Summary',
                    hintText: 'What does this skill help with?',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: whenCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Best Used When (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stepsCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Steps (one per line)',
                    hintText: '1. Put on shoes\n2. Walk 10 minutes outside',
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: AppColors.sosRed)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty ||
                    summaryCtrl.text.trim().isEmpty) {
                  setDialogState(
                    () => error = 'Title and Summary are required.',
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('Save Skill'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final steps = stepsCtrl.text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      if (existing?.customDbId != null) {
        await db.updateCustomSkillById(
          id: existing!.customDbId!,
          title: titleCtrl.text.trim(),
          category: category,
          summary: summaryCtrl.text.trim(),
          whenToUse: whenCtrl.text.trim(),
          steps: steps,
        );
      } else {
        await db.insertCustomSkill(
          CustomSkillsCompanion.insert(
            title: titleCtrl.text.trim(),
            category: category,
            summary: summaryCtrl.text.trim(),
            whenToUse: Value(whenCtrl.text.trim()),
            steps: Value(steps),
          ),
        );
      }
    }
  } finally {
    titleCtrl.dispose();
    summaryCtrl.dispose();
    whenCtrl.dispose();
    stepsCtrl.dispose();
  }
}
