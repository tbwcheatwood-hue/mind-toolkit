import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

class AppLockConfig {
  const AppLockConfig({
    this.enabled = false,
    this.biometricEnabled = false,
    this.timeoutSeconds = 60,
  });

  final bool enabled;
  final bool biometricEnabled;
  final int timeoutSeconds;

  AppLockConfig copyWith({
    bool? enabled,
    bool? biometricEnabled,
    int? timeoutSeconds,
  }) {
    return AppLockConfig(
      enabled: enabled ?? this.enabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
    );
  }
}

class AppLockService {
  AppLockService(this.db, {this.kdfIterations = 100000});

  static const _kEnabled = 'lock_enabled';
  static const _kPinSalt = 'lock_pin_salt';
  static const _kPinHash = 'lock_pin_hash';
  static const _kBiometricEnabled = 'lock_biometric_enabled';
  static const _kTimeoutSeconds = 'lock_timeout_seconds';

  final AppDatabase db;
  final int kdfIterations;

  static List<int> _randomBytes(int length) {
    final rng = Random.secure();
    return List<int>.generate(length, (_) => rng.nextInt(256));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<List<int>> _hashPin(String pin, List<int> salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: kdfIterations,
      bits: 256,
    );
    final key = await pbkdf2.deriveKeyFromPassword(
      password: pin,
      nonce: salt,
    );
    return key.extractBytes();
  }

  Future<AppLockConfig> loadConfig() async {
    final enabled = (await db.getMeta(_kEnabled)) == 'true';
    final hasHash = (await db.getMeta(_kPinHash))?.isNotEmpty ?? false;
    final biometric = (await db.getMeta(_kBiometricEnabled)) == 'true';
    final timeoutRaw = await db.getMeta(_kTimeoutSeconds);
    final timeout = int.tryParse(timeoutRaw ?? '') ?? 60;

    return AppLockConfig(
      enabled: enabled && hasHash,
      biometricEnabled: biometric && enabled && hasHash,
      timeoutSeconds: timeout,
    );
  }

  /// Stores a salted PBKDF2-HMAC-SHA256 hash of [pin] (never plaintext).
  Future<void> setPin(String pin) async {
    final trimmed = pin.trim();
    if (trimmed.length < 4 || trimmed.length > 12) {
      throw const FormatException('PIN must be 4 to 12 characters.');
    }

    final salt = _randomBytes(16);
    final hash = await _hashPin(trimmed, salt);

    await db.setMeta(_kPinSalt, base64Encode(salt));
    await db.setMeta(_kPinHash, base64Encode(hash));
    await db.setMeta(_kEnabled, 'true');
  }

  Future<bool> verifyPin(String pin) async {
    final saltB64 = await db.getMeta(_kPinSalt);
    final hashB64 = await db.getMeta(_kPinHash);
    if (saltB64 == null || hashB64 == null) return false;

    final salt = base64Decode(saltB64);
    final expectedHash = base64Decode(hashB64);
    final candidateHash = await _hashPin(pin.trim(), salt);
    return _constantTimeEquals(candidateHash, expectedHash);
  }

  Future<bool> disableLock(String currentPin) async {
    final ok = await verifyPin(currentPin);
    if (!ok) return false;
    await db.setMeta(_kEnabled, 'false');
    await db.setMeta(_kBiometricEnabled, 'false');
    await db.deleteMeta(_kPinSalt);
    await db.deleteMeta(_kPinHash);
    return true;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await db.setMeta(_kBiometricEnabled, enabled ? 'true' : 'false');
  }

  Future<void> setTimeoutSeconds(int seconds) async {
    await db.setMeta(_kTimeoutSeconds, seconds.toString());
  }

  static bool shouldLockAfterBackground({
    required DateTime? pausedAt,
    required DateTime now,
    required AppLockConfig config,
  }) {
    if (!config.enabled) return false;
    if (pausedAt == null) return false;
    if (config.timeoutSeconds <= 0) return true;
    return now.difference(pausedAt).inSeconds >= config.timeoutSeconds;
  }
}

class AppLockConfigNotifier extends AsyncNotifier<AppLockConfig> {
  @override
  Future<AppLockConfig> build() async {
    final service = ref.watch(appLockServiceProvider);
    return service.loadConfig();
  }

  Future<void> setPin(String pin) async {
    final service = ref.read(appLockServiceProvider);
    await service.setPin(pin);
    state = AsyncData(await service.loadConfig());
  }

  Future<bool> verifyPin(String pin) =>
      ref.read(appLockServiceProvider).verifyPin(pin);

  Future<bool> disableLock(String currentPin) async {
    final service = ref.read(appLockServiceProvider);
    final ok = await service.disableLock(currentPin);
    if (ok) {
      state = AsyncData(await service.loadConfig());
    }
    return ok;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final service = ref.read(appLockServiceProvider);
    await service.setBiometricEnabled(enabled);
    state = AsyncData(await service.loadConfig());
  }

  Future<void> setTimeoutSeconds(int seconds) async {
    final service = ref.read(appLockServiceProvider);
    await service.setTimeoutSeconds(seconds);
    state = AsyncData(await service.loadConfig());
  }
}

final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(ref.watch(appDatabaseProvider)),
);

final appLockConfigProvider =
    AsyncNotifierProvider<AppLockConfigNotifier, AppLockConfig>(
  AppLockConfigNotifier.new,
);
