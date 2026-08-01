import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../features/pairing/pairing_controller.dart';

class SecureDeviceStore implements DeviceTokenStore {
  SecureDeviceStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'anythingllm_device_token';
  final FlutterSecureStorage _storage;

  @override
  Future<void> saveToken(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<void> clearToken() {
    return _storage.delete(key: _tokenKey);
  }
}
