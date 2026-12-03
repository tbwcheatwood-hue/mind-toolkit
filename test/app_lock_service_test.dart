import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/security/app_lock_service.dart';

void main() {
  late AppDatabase db;
  late AppLockService lockService;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    lockService = AppLockService(db, kdfIterations: 1000);
  });

  tearDown(() async {
    await db.close();
  });

  test('PIN is stored as salted hash (never plaintext) and verifies correctly',
      () async {
    await lockService.setPin('2468');

    final config = await lockService.loadConfig();
    expect(config.enabled, isTrue);

    final storedHash = await db.getMeta('lock_pin_hash');
    final storedSalt = await db.getMeta('lock_pin_salt');
    expect(storedHash, isNotNull);
    expect(storedSalt, isNotNull);
    expect(storedHash, isNot('2468'));
    expect(storedHash!.contains('2468'), isFalse);

    expect(await lockService.verifyPin('2468'), isTrue);
    expect(await lockService.verifyPin('1111'), isFalse);

    expect(await lockService.disableLock('1111'), isFalse);
    expect(await lockService.disableLock('2468'), isTrue);

    final disabledConfig = await lockService.loadConfig();
    expect(disabledConfig.enabled, isFalse);
  });

  test('shouldLockAfterBackground enforces configured timeout', () {
    const enabled60 = AppLockConfig(enabled: true, timeoutSeconds: 60);
    const enabledImmediate = AppLockConfig(enabled: true, timeoutSeconds: 0);
    const disabled = AppLockConfig(enabled: false, timeoutSeconds: 0);

    final t0 = DateTime.utc(2026, 12, 3, 12, 0, 0);

    expect(
      AppLockService.shouldLockAfterBackground(
        pausedAt: t0,
        now: t0.add(const Duration(seconds: 30)),
        config: enabled60,
      ),
      isFalse,
    );
    expect(
      AppLockService.shouldLockAfterBackground(
        pausedAt: t0,
        now: t0.add(const Duration(seconds: 60)),
        config: enabled60,
      ),
      isTrue,
    );
    expect(
      AppLockService.shouldLockAfterBackground(
        pausedAt: t0,
        now: t0.add(const Duration(seconds: 1)),
        config: enabledImmediate,
      ),
      isTrue,
    );
    expect(
      AppLockService.shouldLockAfterBackground(
        pausedAt: t0,
        now: t0.add(const Duration(minutes: 10)),
        config: disabled,
      ),
      isFalse,
    );
  });
}
