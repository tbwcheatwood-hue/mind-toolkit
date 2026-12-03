import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

Future<void> showSafetyPlanSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const SizedBox(
      height: 620,
      child: SafetyPlanView(),
    ),
  );
}

class SafetyPlanView extends ConsumerWidget {
  const SafetyPlanView({super.key});

  static const _sections = [
    (
      key: 'warning_sign',
      title: '1. Personal Warning Signs',
      subtitle: 'Thoughts, moods, or physical cues that a rough wave is starting.',
      icon: Icons.warning_amber_outlined,
      showPhone: false,
    ),
    (
      key: 'coping_strategy',
      title: '2. Internal Coping Steps',
      subtitle: 'Things you can do on your own right away to self-soothe.',
      icon: Icons.self_improvement_outlined,
      showPhone: false,
    ),
    (
      key: 'distraction',
      title: '3. Distractions & Safe Places',
      subtitle: 'Healthy activities, calming environments, or places to go.',
      icon: Icons.park_outlined,
      showPhone: false,
    ),
    (
      key: 'contact',
      title: '4. Trusted Contacts',
      subtitle: 'Friends or family you can call or text.',
      icon: Icons.people_outline,
      showPhone: true,
    ),
    (
      key: 'crisis_resource',
      title: '5. Crisis Resources',
      subtitle: 'Clinicians, local crisis teams, or 24/7 helplines.',
      icon: Icons.local_hospital_outlined,
      showPhone: true,
    ),
  ];

  Future<void> _callPhone(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+*#]'), '');
    final uri = Uri.parse('tel:$cleaned');
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not dial $phone on this device.')),
      );
    }
  }

  Future<void> _copyText(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "$value" to clipboard.')),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    required String defaultCategory,
    SafetyPlanItem? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final detailsCtrl = TextEditingController(text: existing?.details ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    var category = existing != null
        ? (existing.category == 'safe_place' ? 'distraction' : existing.category)
        : defaultCategory;
    String? error;

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            final isContactOrCrisis =
                category == 'contact' || category == 'crisis_resource';
            return AlertDialog(
              title: Text(
                existing == null
                    ? 'Add Safety Plan Entry'
                    : 'Edit Safety Plan Entry',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Section'),
                      items: const [
                        DropdownMenuItem(
                          value: 'warning_sign',
                          child: Text('Warning Signs'),
                        ),
                        DropdownMenuItem(
                          value: 'coping_strategy',
                          child: Text('Internal Coping Steps'),
                        ),
                        DropdownMenuItem(
                          value: 'distraction',
                          child: Text('Distractions & Safe Places'),
                        ),
                        DropdownMenuItem(
                          value: 'contact',
                          child: Text('Trusted Contacts'),
                        ),
                        DropdownMenuItem(
                          value: 'crisis_resource',
                          child: Text('Crisis Resources'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: isContactOrCrisis
                            ? 'Name / Organization'
                            : 'Step or Warning Sign',
                      ),
                    ),
                    if (isContactOrCrisis) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number (optional)',
                          hintText: 'e.g., 988 or 555-0142',
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: detailsCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Note / Details (optional)',
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        error!,
                        style: const TextStyle(color: AppColors.sosRed),
                      ),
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
                    if (titleCtrl.text.trim().isEmpty) {
                      setDialogState(() => error = 'Please enter a title.');
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        ),
      );

      if (saved == true) {
        final db = ref.read(appDatabaseProvider);
        final detailsText = detailsCtrl.text.trim();
        final phoneText = phoneCtrl.text.trim();
        if (existing != null) {
          await db.updateSafetyPlanItemById(
            id: existing.id,
            category: category,
            title: titleCtrl.text.trim(),
            details: detailsText.isEmpty ? null : detailsText,
            phone: phoneText.isEmpty ? null : phoneText,
          );
        } else {
          await db.upsertSafetyPlanItem(
            SafetyPlanItemsCompanion.insert(
              category: category,
              title: titleCtrl.text.trim(),
              details: Value(detailsText.isEmpty ? null : detailsText),
              phone: Value(phoneText.isEmpty ? null : phoneText),
            ),
          );
        }
      }
    } finally {
      titleCtrl.dispose();
      detailsCtrl.dispose();
      phoneCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(allSafetyPlanItemsProvider);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Personal Safety Plan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Text(
                      'Stored 100% locally in your encrypted database.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openEditor(
                    context,
                    ref,
                    defaultCategory: 'coping_strategy',
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ..._sections.map((section) {
                      final sectionItems = items.where((item) {
                        if (section.key == 'distraction') {
                          return item.category == 'distraction' ||
                              item.category == 'safe_place';
                        }
                        return item.category == section.key;
                      }).toList();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    section.icon,
                                    size: 18,
                                    color: AppColors.copper,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      section.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Add to ${section.title}',
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => _openEditor(
                                      context,
                                      ref,
                                      defaultCategory: section.key,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                section.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              if (section.key == 'crisis_resource') ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.sosRed.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          '988 Suicide & Crisis Lifeline (24/7)',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            _callPhone(context, '988'),
                                        child: const Text('Call 988'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              if (sectionItems.isEmpty)
                                const Text(
                                  'No entries yet — tap + to add.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                )
                              else
                                ...sectionItems.map((item) {
                                  final phone = item.phone?.trim() ?? '';
                                  final details = item.details?.trim() ?? '';
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: Text(item.title),
                                    subtitle: (phone.isNotEmpty ||
                                            details.isNotEmpty)
                                        ? Text(
                                            [
                                              if (phone.isNotEmpty) phone,
                                              if (details.isNotEmpty) details,
                                            ].join(' • '),
                                            style: const TextStyle(
                                              color: AppColors.textMuted,
                                            ),
                                          )
                                        : null,
                                    trailing: Wrap(
                                      spacing: 2,
                                      children: [
                                        if (phone.isNotEmpty) ...[
                                          IconButton(
                                            tooltip: 'Call $phone',
                                            icon: const Icon(
                                              Icons.phone,
                                              size: 18,
                                              color: AppColors.sage,
                                            ),
                                            onPressed: () =>
                                                _callPhone(context, phone),
                                          ),
                                          IconButton(
                                            tooltip: 'Copy $phone',
                                            icon: const Icon(
                                              Icons.copy,
                                              size: 17,
                                            ),
                                            onPressed: () =>
                                                _copyText(context, phone),
                                          ),
                                        ],
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                          ),
                                          onPressed: () => _openEditor(
                                            context,
                                            ref,
                                            defaultCategory: section.key,
                                            existing: item,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                          ),
                                          onPressed: () => ref
                                              .read(appDatabaseProvider)
                                              .deleteSafetyPlanItem(item.id),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
