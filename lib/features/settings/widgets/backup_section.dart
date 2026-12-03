import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/backup/auto_backup_service.dart';

class BackupSection extends StatelessWidget {
  const BackupSection({
    super.key,
    required this.busy,
    required this.statusMessage,
    required this.autoBackupConfig,
    required this.onExportEncrypted,
    required this.onExportPlainJson,
    required this.onImportMerge,
    required this.onImportReplace,
    required this.onUpdateAutoBackup,
    required this.onRunAutoBackupNow,
  });

  final bool busy;
  final String? statusMessage;
  final AutoBackupConfig autoBackupConfig;

  final ValueChanged<String> onExportEncrypted;
  final VoidCallback onExportPlainJson;
  final VoidCallback onImportMerge;
  final VoidCallback onImportReplace;
  final Future<void> Function({
    required bool enabled,
    required String directoryPath,
    required int keepCount,
    String? passphrase,
    bool clearPassphrase,
  }) onUpdateAutoBackup;
  final VoidCallback onRunAutoBackupNow;

  Future<String?> _promptPassphrase(
    BuildContext context, {
    required String title,
    required String subtitle,
    bool requireConfirmation = true,
  }) async {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? err;

    try {
      final result = await showDialog<String>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Passphrase'),
                ),
                if (requireConfirmation) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Confirm Passphrase',
                      errorText: err,
                    ),
                  ),
                ] else if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!, style: const TextStyle(color: AppColors.sosRed)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final p1 = passCtrl.text;
                  if (p1.length < 4) {
                    setDialogState(
                      () => err = 'Enter at least 4 characters.',
                    );
                    return;
                  }
                  if (requireConfirmation && p1 != confirmCtrl.text) {
                    setDialogState(() => err = 'Passphrases do not match.');
                    return;
                  }
                  Navigator.pop(ctx, p1);
                },
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      );
      return result;
    } finally {
      passCtrl.dispose();
      confirmCtrl.dispose();
    }
  }

  Future<void> _confirmPlainJsonExport(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unencrypted JSON Warning'),
        content: const Text(
          'Plain JSON backups are NOT encrypted. Anyone with access to the '
          'exported file can read your diary entries, thought records, and safety plan.\n\n'
          'Prefer Encrypted Backup (.mtbackup) for syncing across devices.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.amber),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Export Plain JSON'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onExportPlainJson();
    }
  }

  Future<String?> _pickDirectoryPath() async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: 'Select Rolling Auto-Backup Folder',
    );
    if (uri == null) return null;
    if (uri.scheme == 'file' || uri.scheme.isEmpty) {
      return uri.toFilePath();
    }
    return uri.toString();
  }

  Future<void> _pickAutoBackupDirectory(BuildContext context) async {
    final dirPath = await _pickDirectoryPath();
    if (dirPath == null || dirPath.trim().isEmpty) return;
    await onUpdateAutoBackup(
      enabled: autoBackupConfig.enabled,
      directoryPath: dirPath,
      keepCount: autoBackupConfig.keepCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Local Data & Backups',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'All entries stay on this device in an encrypted SQLite database. '
          'Use conflict-safe backups to transfer or sync across devices.',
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
          leading: const Icon(Icons.lock_outline, color: AppColors.copper),
          title: const Text('Export Encrypted Backup (.mtbackup)'),
          subtitle: const Text(
            'AES-256-GCM passphrase-encrypted archive (recommended)',
          ),
          enabled: !busy,
          onTap: () async {
            final pass = await _promptPassphrase(
              context,
              title: 'Encrypt Backup',
              subtitle:
                  'Choose a passphrase to protect your .mtbackup file. You will need it to restore.',
            );
            if (pass != null) onExportEncrypted(pass);
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.merge_type, color: AppColors.sage),
          title: const Text('Import & Merge Backup (Conflict-Safe)'),
          subtitle: const Text(
            'Supports .mtbackup & .json; deduplicates by UUID and keeps newest edit',
          ),
          enabled: !busy,
          onTap: onImportMerge,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restore, color: AppColors.amber),
          title: const Text('Import & Replace All Data'),
          subtitle: const Text(
            'Overwrite local database with a .mtbackup or .json file',
          ),
          enabled: !busy,
          onTap: onImportReplace,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.warning_amber_rounded, color: AppColors.textMuted),
          title: const Text('Export Plain JSON (Unencrypted)'),
          subtitle: const Text('Readable plaintext JSON — use only in secure folders'),
          enabled: !busy,
          onTap: () => _confirmPlainJsonExport(context),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rolling Daily Auto-Backups'),
                subtitle: Text(
                  autoBackupConfig.directoryPath.isEmpty
                      ? 'Select a local or synced folder to keep rolling snapshots.'
                      : 'Folder: ${autoBackupConfig.directoryPath}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                value: autoBackupConfig.enabled,
                activeThumbColor: AppColors.copper,
                onChanged: busy
                    ? null
                    : (v) async {
                        if (v && autoBackupConfig.directoryPath.isEmpty) {
                          final picked = await _pickDirectoryPath();
                          if (picked == null || picked.trim().isEmpty) return;
                          await onUpdateAutoBackup(
                            enabled: true,
                            directoryPath: picked,
                            keepCount: autoBackupConfig.keepCount,
                          );
                          return;
                        }
                        await onUpdateAutoBackup(
                          enabled: v,
                          directoryPath: autoBackupConfig.directoryPath,
                          keepCount: autoBackupConfig.keepCount,
                        );
                      },
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _pickAutoBackupDirectory(context),
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: const Text('Choose Folder'),
                  ),
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<int>(
                      initialValue:
                          [3, 5, 10, 20].contains(autoBackupConfig.keepCount)
                              ? autoBackupConfig.keepCount
                              : 5,
                      decoration: const InputDecoration(labelText: 'Keep Last'),
                      items: const [
                        DropdownMenuItem(value: 3, child: Text('3 files')),
                        DropdownMenuItem(value: 5, child: Text('5 files')),
                        DropdownMenuItem(value: 10, child: Text('10 files')),
                        DropdownMenuItem(value: 20, child: Text('20 files')),
                      ],
                      onChanged: busy
                          ? null
                          : (v) {
                              if (v != null) {
                                onUpdateAutoBackup(
                                  enabled: autoBackupConfig.enabled,
                                  directoryPath: autoBackupConfig.directoryPath,
                                  keepCount: v,
                                );
                              }
                            },
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            final pass = await _promptPassphrase(
                              context,
                              title: 'Auto-Backup Passphrase',
                              subtitle:
                                  'Set a passphrase so rolling auto-backups save as encrypted .mtbackup files.',
                            );
                            if (pass != null) {
                              await onUpdateAutoBackup(
                                enabled: autoBackupConfig.enabled,
                                directoryPath: autoBackupConfig.directoryPath,
                                keepCount: autoBackupConfig.keepCount,
                                passphrase: pass,
                              );
                            }
                          },
                    icon: Icon(
                      autoBackupConfig.hasPassphrase
                          ? Icons.verified_user
                          : Icons.key_outlined,
                      size: 16,
                    ),
                    label: Text(
                      autoBackupConfig.hasPassphrase
                          ? 'Encrypted (.mtbackup)'
                          : 'Set Passphrase',
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : onRunAutoBackupNow,
                    icon: const Icon(Icons.backup_outlined, size: 16),
                    label: const Text('Run Now'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
