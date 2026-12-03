import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class BackupSection extends StatelessWidget {
  const BackupSection({
    super.key,
    required this.busy,
    required this.statusMessage,
    required this.onExport,
    required this.onImportMerge,
    required this.onImportReplace,
  });

  final bool busy;
  final String? statusMessage;
  final VoidCallback onExport;
  final VoidCallback onImportMerge;
  final VoidCallback onImportReplace;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Local Data & Privacy',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'All entries stay on this device in a local SQLite database. '
          'Use JSON backups to transfer data between your PC and Android phone.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        if (statusMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(statusMessage!),
          ),
          const SizedBox(height: 10),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.upload_file, color: AppColors.copper),
          title: const Text('Export Backup (.json)'),
          subtitle: const Text('Save Diary, Thought Records, and Safety Plan'),
          enabled: !busy,
          onTap: onExport,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.download_outlined, color: AppColors.sage),
          title: const Text('Import & Merge Backup (.json)'),
          subtitle: const Text('Add records from a backup without wiping current data'),
          enabled: !busy,
          onTap: onImportMerge,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restore, color: AppColors.amber),
          title: const Text('Import & Replace All Data'),
          subtitle: const Text('Overwrite local database with a backup file'),
          enabled: !busy,
          onTap: onImportReplace,
        ),
      ],
    );
  }
}
