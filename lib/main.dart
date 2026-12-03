import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/backup/auto_backup_service.dart';
import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/database/encrypted_database_opener.dart';
import 'core/security/database_key_service.dart';
import 'core/security/secret_store.dart';
import 'features/lock/app_lock_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _AppBootstrapGate());
}

class _AppBootstrapGate extends StatefulWidget {
  const _AppBootstrapGate();

  @override
  State<_AppBootstrapGate> createState() => _AppBootstrapGateState();
}

class _AppBootstrapGateState extends State<_AppBootstrapGate> {
  final _passphraseCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  DatabaseKeyService? _keyService;
  DatabaseKeyStatus? _status;
  AppDatabase? _database;
  String? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _initKeyAndDatabase();
  }

  @override
  void dispose() {
    _passphraseCtrl.dispose();
    _confirmCtrl.dispose();
    _database?.close();
    super.dispose();
  }

  Future<void> _initKeyAndDatabase() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final supportDir = await getApplicationSupportDirectory();
      final keyService = DatabaseKeyService(
        secretStore: FlutterSecureSecretStore(),
        supportDirectory: supportDir,
      );
      _keyService = keyService;

      final resolution = await keyService.resolveKey();
      if (resolution.status == DatabaseKeyStatus.ready &&
          resolution.hexKey != null) {
        await _openEncryptedDb(resolution.hexKey!);
        return;
      }

      if (!mounted) return;
      setState(() {
        _status = resolution.status;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to initialize encrypted storage: $e';
        _busy = false;
      });
    }
  }

  Future<void> _openEncryptedDb(String hexKey) async {
    final dbFile = await defaultDatabaseFile();
    final executor = await openEncryptedExecutor(
      dbFile: dbFile,
      hexKey: hexKey,
    );
    final db = AppDatabase(executor);
    // Run daily rolling auto-backup silently in background if enabled & due.
    AutoBackupService(
      db: db,
      secretStore: FlutterSecureSecretStore(),
    ).runIfDue().ignore();

    if (!mounted) {
      await db.close();
      return;
    }
    setState(() {
      _database = db;
      _status = DatabaseKeyStatus.ready;
      _busy = false;
    });
  }

  Future<void> _submitPassphrase() async {
    final keyService = _keyService;
    if (keyService == null) return;

    final pass = _passphraseCtrl.text;
    if (_status == DatabaseKeyStatus.passphraseSetupRequired) {
      if (pass.trim().length < 6) {
        setState(() => _error = 'Passphrase must be at least 6 characters.');
        return;
      }
      if (pass != _confirmCtrl.text) {
        setState(() => _error = 'Passphrases do not match.');
        return;
      }
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final hexKey = _status == DatabaseKeyStatus.passphraseSetupRequired
          ? await keyService.setupPassphraseFallback(pass)
          : await keyService.unlockWithPassphrase(pass);
      if (hexKey == null) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = 'Incorrect database passphrase.';
        });
        return;
      }
      await _openEncryptedDb(hexKey);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Unlock failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = _database;
    if (db != null) {
      return ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MindToolkitApp(),
      );
    }

    final isSetup = _status == DatabaseKeyStatus.passphraseSetupRequired;

    return MaterialApp(
      title: 'Mind Toolkit',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _busy
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 14),
                      Text('Opening encrypted local database...'),
                    ],
                  )
                : Card(
                    margin: const EdgeInsets.all(24),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSetup
                                ? 'Create Local Encryption Passphrase'
                                : 'Unlock Encrypted Database',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isSetup
                                ? 'System keyring is unavailable on this device. '
                                    'Create a passphrase to protect your local SQLite database.'
                                : 'Enter your local database passphrase to continue.',
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _passphraseCtrl,
                            obscureText: true,
                            onSubmitted: isSetup ? null : (_) => _submitPassphrase(),
                            decoration: const InputDecoration(
                              labelText: 'Database Passphrase',
                            ),
                          ),
                          if (isSetup) ...[
                            const SizedBox(height: 10),
                            TextField(
                              controller: _confirmCtrl,
                              obscureText: true,
                              onSubmitted: (_) => _submitPassphrase(),
                              decoration: const InputDecoration(
                                labelText: 'Confirm Passphrase',
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _error!,
                              style: const TextStyle(color: AppColors.sosRed),
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _submitPassphrase,
                              child: Text(isSetup ? 'Encrypt & Open' : 'Unlock'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class MindToolkitApp extends ConsumerWidget {
  const MindToolkitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Mind Toolkit',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      builder: (context, child) => AppLockGate(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
