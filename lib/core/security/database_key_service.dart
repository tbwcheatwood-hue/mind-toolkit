import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'secret_store.dart';

enum DatabaseKeyStatus {
  ready,
  passphraseRequired,
  passphraseSetupRequired,
}

class DatabaseKeyResolution {
  const DatabaseKeyResolution({
    required this.status,
    this.hexKey,
    this.usedPassphraseFallback = false,
  });

  final DatabaseKeyStatus status;
  final String? hexKey;
  final bool usedPassphraseFallback;
}

class DatabaseKeyService {
  DatabaseKeyService({
    required this.secretStore,
    required this.supportDirectory,
    this.kdfIterations = 120000,
  });

  static const String _secretStorageKey = 'mind_toolkit_db_key_v1';
  static const String _passphraseMetaFilename = 'mind_toolkit_db_passphrase.json';
  static final RegExp _hex64Pattern = RegExp(r'^[0-9a-fA-F]{64}$');

  final KeyValueSecretStore secretStore;
  final Directory supportDirectory;
  final int kdfIterations;

  File get _passphraseMetaFile =>
      File(p.join(supportDirectory.path, _passphraseMetaFilename));

  static String _bytesToHex(List<int> bytes) {
    final buf = StringBuffer();
    for (final b in bytes) {
      buf.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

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

  Future<String> _deriveKeyHex(
    String passphrase,
    List<int> salt,
    int iterations,
  ) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
    final keyBytes = await secretKey.extractBytes();
    return _bytesToHex(keyBytes);
  }

  Future<List<int>> _computeVerifier(String hexKey) async {
    final digest = await Sha256().hash(utf8.encode('$hexKey|verify'));
    return digest.bytes;
  }

  /// Resolves the 256-bit hex encryption key for SQLCipher.
  /// Prefers OS-backed secure storage; falls back to passphrase metadata when
  /// the platform keyring is unavailable (e.g. headless/minimal Linux).
  Future<DatabaseKeyResolution> resolveKey() async {
    if (_passphraseMetaFile.existsSync()) {
      return const DatabaseKeyResolution(
        status: DatabaseKeyStatus.passphraseRequired,
        usedPassphraseFallback: true,
      );
    }

    try {
      final existing = await secretStore.read(_secretStorageKey);
      if (existing != null && _hex64Pattern.hasMatch(existing)) {
        return DatabaseKeyResolution(
          status: DatabaseKeyStatus.ready,
          hexKey: existing,
        );
      }

      final freshHex = _bytesToHex(_randomBytes(32));
      await secretStore.write(_secretStorageKey, freshHex);
      final verified = await secretStore.read(_secretStorageKey);
      if (verified != freshHex) {
        return const DatabaseKeyResolution(
          status: DatabaseKeyStatus.passphraseSetupRequired,
          usedPassphraseFallback: true,
        );
      }
      return DatabaseKeyResolution(
        status: DatabaseKeyStatus.ready,
        hexKey: freshHex,
      );
    } catch (_) {
      return const DatabaseKeyResolution(
        status: DatabaseKeyStatus.passphraseSetupRequired,
        usedPassphraseFallback: true,
      );
    }
  }

  /// Initializes local passphrase key derivation when OS keyring is unavailable.
  /// Never stores the passphrase or derived key—only salt, iteration count, and verifier hash.
  Future<String> setupPassphraseFallback(String passphrase) async {
    if (passphrase.trim().length < 6) {
      throw const FormatException(
        'Passphrase must be at least 6 characters.',
      );
    }

    if (!supportDirectory.existsSync()) {
      supportDirectory.createSync(recursive: true);
    }

    final salt = _randomBytes(16);
    final hexKey = await _deriveKeyHex(passphrase, salt, kdfIterations);
    final verifier = await _computeVerifier(hexKey);

    final meta = {
      'version': 1,
      'iterations': kdfIterations,
      'salt': base64Encode(salt),
      'verifier': base64Encode(verifier),
    };
    await _passphraseMetaFile.writeAsString(jsonEncode(meta), flush: true);
    return hexKey;
  }

  /// Derives and verifies the SQLCipher key from a previously configured passphrase.
  /// Returns null if the passphrase does not match.
  Future<String?> unlockWithPassphrase(String passphrase) async {
    if (!_passphraseMetaFile.existsSync()) return null;

    final raw = jsonDecode(await _passphraseMetaFile.readAsString());
    if (raw is! Map<String, dynamic>) return null;

    final iterations = (raw['iterations'] as num?)?.toInt() ?? kdfIterations;
    final saltB64 = raw['salt'] as String?;
    final verifierB64 = raw['verifier'] as String?;
    if (saltB64 == null || verifierB64 == null) return null;

    final salt = base64Decode(saltB64);
    final expectedVerifier = base64Decode(verifierB64);
    final candidateHex = await _deriveKeyHex(passphrase, salt, iterations);
    final candidateVerifier = await _computeVerifier(candidateHex);

    if (!_constantTimeEquals(candidateVerifier, expectedVerifier)) {
      return null;
    }
    return candidateHex;
  }
}
