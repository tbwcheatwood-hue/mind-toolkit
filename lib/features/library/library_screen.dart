import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/widgets/suds_widgets.dart';
import 'controllers/library_controller.dart';
import 'models/skill_card.dart';
import 'widgets/custom_skill_dialog.dart';
import 'widgets/skill_card_tile.dart';

export 'models/skill_card.dart' show LibraryItem, SkillCardItem;

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String _selectedCategory = 'All';
  String _query = '';

  static const _categories = [
    'All',
    'Pinned',
    'Custom',
    'DBT Distress Tolerance',
    'DBT Interpersonal',
    'CBT Core',
    'Psychoeducation',
  ];

  Future<void> _logSkillPractice(SkillCardItem item) async {
    final result = await showSudsSessionDialog(
      context,
      skillTitle: item.title,
    );
    if (result == null) return;

    await ref.read(appDatabaseProvider).insertSkillSessionLog(
          SkillSessionLogsCompanion.insert(
            skillId: item.id,
            skillTitle: item.title,
            source: 'library',
            sudsBefore: Value(result.before),
            sudsAfter: Value(result.after),
          ),
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged practice for ${item.title}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mergedAsync = ref.watch(mergedSkillCardsProvider);

    return mergedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load library: $e')),
      data: (allItems) {
        final filtered = allItems.where((item) {
          final matchCat = switch (_selectedCategory) {
            'All' => true,
            'Pinned' => item.isPinned,
            'Custom' => item.isCustom,
            _ => item.category == _selectedCategory,
          };
          final matchQuery = _query.isEmpty ||
              item.title.toLowerCase().contains(_query) ||
              item.summary.toLowerCase().contains(_query) ||
              item.steps.any((s) => s.toLowerCase().contains(_query));
          return matchCat && matchQuery;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Skills & Info Library',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => showCustomSkillDialog(
                    context,
                    db: ref.read(appDatabaseProvider),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Custom Skill'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Offline CBT/DBT quick-reference cards, custom coping skills, and pinned favorites.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search skills (e.g., DEAR MAN, anxiety, TIPP)...',
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No skills matched your search.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...filtered.map(
                (item) => SkillCardTile(
                  item: item,
                  onTogglePin: () => ref
                      .read(appDatabaseProvider)
                      .togglePinSkill(item.id),
                  onLogPractice: () => _logSkillPractice(item),
                  onEdit: item.isCustom
                      ? () => showCustomSkillDialog(
                            context,
                            db: ref.read(appDatabaseProvider),
                            existing: item,
                          )
                      : null,
                  onDelete: item.isCustom && item.customDbId != null
                      ? () => ref
                          .read(appDatabaseProvider)
                          .deleteCustomSkill(item.customDbId!)
                      : null,
                ),
              ),
          ],
        );
      },
    );
  }
}
