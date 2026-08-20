import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static final _storage = FlutterSecureStorage();
  static const _keyUser = 'logged_user';

  static Future<void> saveUser(String username) async {
    await _storage.write(key: _keyUser, value: username);
  }

  static Future<String?> getUser() async {
    return await _storage.read(key: _keyUser);
  }

  static Future<void> logout() async {
    await _storage.delete(key: _keyUser);
  }
}
