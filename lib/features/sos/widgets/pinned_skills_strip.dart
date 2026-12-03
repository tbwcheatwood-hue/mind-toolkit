import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/widgets/suds_widgets.dart';
import '../../library/controllers/library_controller.dart';
import '../../library/models/skill_card.dart';

class PinnedSkillsStrip extends ConsumerWidget {
  const PinnedSkillsStrip({super.key, this.initialSuds});

  final int? initialSuds;

  Future<void> _openSkillSheet(
    BuildContext context,
    WidgetRef ref,
    SkillCardItem item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                item.category,
                style: const TextStyle(fontSize: 12, color: AppColors.copper),
              ),
              const SizedBox(height: 8),
              Text(item.summary),
              if (item.whenToUse.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Best used when: ${item.whenToUse}',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
              const SizedBox(height: 12),
              ...item.steps.map(
                (step) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: AppColors.sage)),
                      Expanded(child: Text(step)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    final result = await showSudsSessionDialog(
                      ctx,
                      skillTitle: item.title,
                      initialBefore: initialSuds,
                    );
                    if (result == null) return;
                    await ref.read(appDatabaseProvider).insertSkillSessionLog(
                          SkillSessionLogsCompanion.insert(
                            skillId: item.id,
                            skillTitle: item.title,
                            source: 'sos',
                            sudsBefore: Value(result.before),
                            sudsAfter: Value(result.after),
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Logged practice for ${item.title}.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Log Practice (SUDS)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mergedAsync = ref.watch(mergedSkillCardsProvider);
    final pinned = (mergedAsync.asData?.value ?? const <SkillCardItem>[])
        .where((s) => s.isPinned)
        .toList();

    if (pinned.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pinned Quick Skills',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: pinned.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(
                      Icons.push_pin,
                      size: 14,
                      color: AppColors.copper,
                    ),
                    label: Text(item.title),
                    onPressed: () => _openSkillSheet(context, ref, item),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
