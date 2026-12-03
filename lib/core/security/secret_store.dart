import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Platform abstraction over OS-backed credential / secret storage.
abstract class KeyValueSecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureSecretStore implements KeyValueSecretStore {
  FlutterSecureSecretStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class InMemorySecretStore implements KeyValueSecretStore {
  InMemorySecretStore({this.throwOnAccess = false});

  final bool throwOnAccess;
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async {
    if (throwOnAccess) {
      throw StateError('Simulated secure storage failure');
    }
    return _values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (throwOnAccess) {
      throw StateError('Simulated secure storage failure');
    }
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (throwOnAccess) {
      throw StateError('Simulated secure storage failure');
    }
    _values.remove(key);
  }
}
