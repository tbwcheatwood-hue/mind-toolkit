import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../models/skill_card.dart';

class SkillCardTile extends StatelessWidget {
  const SkillCardTile({
    super.key,
    required this.item,
    required this.onTogglePin,
    required this.onLogPractice,
    this.onEdit,
    this.onDelete,
  });

  final SkillCardItem item;
  final VoidCallback onTogglePin;
  final VoidCallback onLogPractice;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (item.isCustom)
              Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Custom',
                  style: TextStyle(fontSize: 11, color: AppColors.lavender),
                ),
              ),
          ],
        ),
        subtitle: Text(
          '${item.category} • ${item.summary}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textMuted),
        ),
        trailing: IconButton(
          tooltip: item.isPinned ? 'Unpin from SOS & top' : 'Pin to SOS & top',
          icon: Icon(
            item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            color: item.isPinned ? AppColors.copper : AppColors.textMuted,
            size: 20,
          ),
          onPressed: onTogglePin,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.whenToUse.isNotEmpty) ...[
            Text(
              'Best used when: ${item.whenToUse}',
              style: const TextStyle(
                color: AppColors.copper,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
          ],
          ...item.steps.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppColors.sage)),
                  Expanded(child: Text(s)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.tonalIcon(
                onPressed: onLogPractice,
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: const Text('Log Practice (SUDS)'),
              ),
              if (item.isCustom && onEdit != null)
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
              if (item.isCustom && onDelete != null)
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: AppColors.sosRed,
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: AppColors.sosRed),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
