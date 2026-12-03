import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/database_provider.dart';
import '../../core/security/app_lock_service.dart';

class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  final _pinCtrl = TextEditingController();
  bool _initialEvaluated = false;
  bool _locked = false;
  bool _checking = false;
  String? _error;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final config = ref.read(appLockConfigProvider).asData?.value;
    if (config == null || !config.enabled) return;

    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _pausedAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final shouldLock = AppLockService.shouldLockAfterBackground(
        pausedAt: _pausedAt,
        now: DateTime.now(),
        config: config,
      );
      _pausedAt = null;
      if (shouldLock && mounted) {
        setState(() {
          _locked = true;
          _error = null;
          _pinCtrl.clear();
        });
        if (config.biometricEnabled) {
          _tryBiometrics();
        }
      }
    }
  }

  Future<void> _unlockWithPin() async {
    final pin = _pinCtrl.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = 'Enter your PIN to unlock.');
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });
    final ok = await ref.read(appLockConfigProvider.notifier).verifyPin(pin);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _checking = false;
        _locked = false;
        _pinCtrl.clear();
      });
    } else {
      setState(() {
        _checking = false;
        _error = 'Incorrect PIN. Please try again.';
      });
    }
  }

  Future<void> _tryBiometrics() async {
    final bio = ref.read(biometricServiceProvider);
    final available = await bio.isAvailable();
    if (!available || !mounted) return;
    final ok = await bio.authenticate(
      reason: 'Unlock Mind Toolkit',
    );
    if (ok && mounted) {
      setState(() {
        _locked = false;
        _error = null;
        _pinCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(appLockConfigProvider);
    final config = configAsync.asData?.value;

    if (config != null && !_initialEvaluated) {
      _initialEvaluated = true;
      if (config.enabled) {
        _locked = true;
        if (config.biometricEnabled) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometrics());
        }
      }
    }

    if (!_locked || config == null || !config.enabled) {
      return widget.child;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 44,
                    color: AppColors.copper,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Mind Toolkit Locked',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter your local PIN to access your entries.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _unlockWithPin(),
                    decoration: InputDecoration(
                      labelText: 'PIN',
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _checking ? null : _unlockWithPin,
                      child: _checking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Unlock'),
                    ),
                  ),
                  if (config.biometricEnabled) ...[
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _tryBiometrics,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Use Biometrics'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
