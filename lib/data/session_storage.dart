import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStorage {
  static const _key = 'user_id';
  final _storage = const FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String userId) => _storage.write(key: _key, value: userId);

  Future<void> clear() => _storage.delete(key: _key);
}
