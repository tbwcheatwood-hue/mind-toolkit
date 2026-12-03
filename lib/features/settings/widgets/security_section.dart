import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/security/app_lock_service.dart';

class SecuritySection extends ConsumerStatefulWidget {
  const SecuritySection({super.key});

  @override
  ConsumerState<SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends ConsumerState<SecuritySection> {
  bool _biometricAvailable = false;
  String? _lockMessage;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final available = await ref.read(biometricServiceProvider).isAvailable();
    if (!mounted) return;
    setState(() => _biometricAvailable = available);
  }

  Future<void> _promptSetPin() async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? err;

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('Set App Lock PIN'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'PIN (4–12 digits)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: confirmCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Confirm PIN',
                    errorText: err,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final p1 = pinCtrl.text.trim();
                  final p2 = confirmCtrl.text.trim();
                  if (p1.length < 4 || p1.length > 12) {
                    setDialogState(
                      () => err = 'PIN must be 4 to 12 characters.',
                    );
                    return;
                  }
                  if (p1 != p2) {
                    setDialogState(() => err = 'PINs do not match.');
                    return;
                  }
                  Navigator.pop(ctx, true);
                },
                child: const Text('Save PIN'),
              ),
            ],
          ),
        ),
      );

      if (saved == true) {
        await ref.read(appLockConfigProvider.notifier).setPin(pinCtrl.text);
        if (!mounted) return;
        setState(() => _lockMessage = 'PIN app lock enabled.');
      }
    } finally {
      pinCtrl.dispose();
      confirmCtrl.dispose();
    }
  }

  Future<void> _promptDisableLock() async {
    final pinCtrl = TextEditingController();
    String? err;

    try {
      final disabled = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('Disable App Lock'),
            content: TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Enter current PIN',
                errorText: err,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final ok = await ref
                      .read(appLockConfigProvider.notifier)
                      .disableLock(pinCtrl.text);
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx, true);
                  } else {
                    setDialogState(() => err = 'Incorrect PIN.');
                  }
                },
                child: const Text('Disable'),
              ),
            ],
          ),
        ),
      );

      if (disabled == true && mounted) {
        setState(() => _lockMessage = 'PIN app lock disabled.');
      }
    } finally {
      pinCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockConfig =
        ref.watch(appLockConfigProvider).asData?.value ?? const AppLockConfig();
    final lockNotifier = ref.read(appLockConfigProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.enhanced_encryption, color: AppColors.sage, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Database Encryption Active (SQLCipher AES-256)',
                style: TextStyle(
                  color: AppColors.sage,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('PIN App Lock'),
          subtitle: const Text(
            'Require a salted PIN when opening or resuming the app.',
          ),
          value: lockConfig.enabled,
          activeThumbColor: AppColors.copper,
          onChanged: (enable) {
            if (enable) {
              _promptSetPin();
            } else {
              _promptDisableLock();
            }
          },
        ),
        if (lockConfig.enabled) ...[
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _promptSetPin,
                icon: const Icon(Icons.pin_outlined, size: 16),
                label: const Text('Change PIN'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: [0, 60, 300, 900].contains(lockConfig.timeoutSeconds)
                      ? lockConfig.timeoutSeconds
                      : 60,
                  decoration: const InputDecoration(
                    labelText: 'Lock After Background',
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Immediately')),
                    DropdownMenuItem(value: 60, child: Text('1 minute')),
                    DropdownMenuItem(value: 300, child: Text('5 minutes')),
                    DropdownMenuItem(value: 900, child: Text('15 minutes')),
                  ],
                  onChanged: (v) {
                    if (v != null) lockNotifier.setTimeoutSeconds(v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Biometric Unlock'),
            subtitle: Text(
              _biometricAvailable
                  ? 'Use device fingerprint or face unlock.'
                  : 'Unavailable on this device/OS.',
            ),
            value: lockConfig.biometricEnabled && _biometricAvailable,
            activeThumbColor: AppColors.copper,
            onChanged: _biometricAvailable
                ? (v) => lockNotifier.setBiometricEnabled(v)
                : null,
          ),
        ],
        if (_lockMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _lockMessage!,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
      ],
    );
  }
}
