import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';

class DiaryLogList extends StatelessWidget {
  const DiaryLogList({
    super.key,
    required this.entries,
    required this.onDelete,
  });

  final List<DiaryEntry> entries;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No check-ins yet. Log your first 30-second Diary Card above.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return Column(
      children: entries.take(15).map((entry) {
        final dateStr =
            '${entry.entryDate.month}/${entry.entryDate.day} '
            '${entry.entryDate.hour.toString().padLeft(2, '0')}:'
            '${entry.entryDate.minute.toString().padLeft(2, '0')}';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(
              '$dateStr  •  Anx ${entry.anxiety} | Ang ${entry.anger} | Sad ${entry.sadness} | Calm ${entry.calm}',
              style: const TextStyle(fontSize: 14),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.skillsUsed.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Skills: ${entry.skillsUsed.join(', ')}',
                      style: const TextStyle(color: AppColors.sage),
                    ),
                  ),
                if (entry.notes != null && entry.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      entry.notes!,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => onDelete(entry.id),
            ),
          ),
        );
      }).toList(),
    );
  }
}
