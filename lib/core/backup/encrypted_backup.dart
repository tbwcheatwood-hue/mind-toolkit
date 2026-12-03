import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

class InvalidBackupPassphraseException implements Exception {
  const InvalidBackupPassphraseException([
    this.message = 'Incorrect backup passphrase or corrupted encrypted backup.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class EncryptedBackupCodec {
  const EncryptedBackupCodec({this.defaultIterations = 150000});

  static const String envelopeFormat = 'mind_toolkit_encrypted_backup';
  static const int envelopeVersion = 1;

  final int defaultIterations;

  static List<int> _randomBytes(int length) {
    final rng = Random.secure();
    return List<int>.generate(length, (_) => rng.nextInt(256));
  }

  Future<SecretKey> _deriveAesKey({
    required String passphrase,
    required List<int> salt,
    required int iterations,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  bool isEncryptedEnvelope(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> &&
          decoded['format'] == envelopeFormat;
    } catch (_) {
      return false;
    }
  }

  Future<String> encrypt(
    String plaintextJson,
    String passphrase, {
    int? iterations,
  }) async {
    if (passphrase.isEmpty) {
      throw const FormatException('Backup passphrase cannot be empty.');
    }

    final iter = iterations ?? defaultIterations;
    final salt = _randomBytes(16);
    final nonce = _randomBytes(12);
    final secretKey = await _deriveAesKey(
      passphrase: passphrase,
      salt: salt,
      iterations: iter,
    );

    final cipher = AesGcm.with256bits();
    final secretBox = await cipher.encrypt(
      utf8.encode(plaintextJson),
      secretKey: secretKey,
      nonce: nonce,
    );

    final envelope = {
      'format': envelopeFormat,
      'version': envelopeVersion,
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': iter,
      'salt': base64Encode(salt),
      'cipher': 'AES-256-GCM',
      'nonce': base64Encode(secretBox.nonce),
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  Future<String> decrypt(String envelopeJson, String passphrase) async {
    final decoded = jsonDecode(envelopeJson);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != envelopeFormat) {
      throw const FormatException('Not a valid encrypted Mind Toolkit backup.');
    }

    final iterations = (decoded['iterations'] as num?)?.toInt();
    final saltB64 = decoded['salt'] as String?;
    final nonceB64 = decoded['nonce'] as String?;
    final cipherB64 = decoded['ciphertext'] as String?;
    final macB64 = decoded['mac'] as String?;
    if (iterations == null ||
        iterations <= 0 ||
        saltB64 == null ||
        nonceB64 == null ||
        cipherB64 == null ||
        macB64 == null) {
      throw const FormatException('Encrypted backup envelope is incomplete.');
    }

    final secretKey = await _deriveAesKey(
      passphrase: passphrase,
      salt: base64Decode(saltB64),
      iterations: iterations,
    );

    final cipher = AesGcm.with256bits();
    final secretBox = SecretBox(
      base64Decode(cipherB64),
      nonce: base64Decode(nonceB64),
      mac: Mac(base64Decode(macB64)),
    );

    try {
      final clearBytes = await cipher.decrypt(secretBox, secretKey: secretKey);
      return utf8.decode(clearBytes);
    } on SecretBoxAuthenticationError {
      throw const InvalidBackupPassphraseException();
    } catch (_) {
      throw const InvalidBackupPassphraseException();
    }
  }
}
