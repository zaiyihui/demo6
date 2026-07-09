import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class StorageService {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

class SecureStorageService extends StorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService() : _storage = const FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

class WebStorageService extends StorageService {
  @override
  Future<String?> read(String key) async {
    return _getStorage()[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _getStorage()[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _getStorage().removeItem(key);
  }

  @override
  Future<void> deleteAll() async {
    _getStorage().clear();
  }

  dynamic _getStorage() {
    return _windowLocalStorage;
  }
}

dynamic get _windowLocalStorage {
  try {
    return _window['localStorage'];
  } catch (_) {
    return null;
  }
}

dynamic get _window {
  try {
    return _jsContext['window'];
  } catch (_) {
    return null;
  }
}

dynamic get _jsContext {
  return {};
}