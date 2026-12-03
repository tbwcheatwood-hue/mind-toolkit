import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';

class ThoughtRecordHistory extends StatelessWidget {
  const ThoughtRecordHistory({
    super.key,
    required this.records,
    required this.searchQuery,
    required this.onDelete,
  });

  final List<ThoughtRecord> records;
  final String searchQuery;
  final ValueChanged<int> onDelete;

  String _formatDistressTag(ThoughtRecord r) {
    if (r.sudsBefore != null && r.sudsAfter != null) {
      final delta = r.sudsAfter! - r.sudsBefore!;
      final deltaStr = delta <= 0 ? '$delta' : '+$delta';
      return ' • SUDS ${r.sudsBefore} → ${r.sudsAfter} ($deltaStr)';
    }
    if (r.intensityBefore != null && r.intensityAfter != null) {
      return ' • ${r.intensityBefore}% → ${r.intensityAfter}%';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = records.where((r) {
      if (searchQuery.isEmpty) return true;
      return r.triggerSituation.toLowerCase().contains(searchQuery) ||
          r.automaticThought.toLowerCase().contains(searchQuery) ||
          r.balancedAlternative.toLowerCase().contains(searchQuery) ||
          r.distortions.any((d) => d.toLowerCase().contains(searchQuery));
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
        final intensityTag = _formatDistressTag(r);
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
              onPressed: () => onDelete(r.id),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Automatic Thought:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                r.automaticThought,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              if (r.distortions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: r.distortions
                      .map(
                        (d) => Chip(
                          label: Text(d, style: const TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Balanced Alternative:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.sage,
                ),
              ),
              Text(r.balancedAlternative),
            ],
          ),
        );
      }).toList(),
    );
  }
}
