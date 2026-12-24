import 'package:sqflite/sqflite.dart';

import '../../domain/models/user.dart';
import '../password_hasher.dart';
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}
class SqliteAuthRepository {
  SqliteAuthRepository(this._db);
  final Database _db;
  Future<User> login(String phone, String password) async {
    final row = await _findByPhone(phone);
    if (row == null) throw const AuthException('Утас эсвэл нууц үг буруу');
    final salt = row['salt'] as String;
    final savedHash = row['password_hash'] as String;
    if (!PasswordHasher.verify(password, salt, savedHash)) {
      throw const AuthException('Утас эсвэл нууц үг буруу');
    }
    return User.fromMap(row);
  }
  Future<User> register(String name, String phone, String password) async {
    final row = await _findByPhone(phone);
    if (row != null) throw const AuthException('Энэ утас бүртгэлтэй байна');
    final user = User(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
    );
    final salt = PasswordHasher.generateSalt();
    await _db.insert('users', {
      ...user.toMap(),
      'password_hash': PasswordHasher.hash(password, salt),
      'salt': salt,
    });
    return user;
  }
  Future<User?> me(String id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }
  Future<Map<String, Object?>?> _findByPhone(String phone) async {
    final rows = await _db.query('users', where: 'phone = ?', whereArgs: [phone]);
    if (rows.isEmpty) return null;
    return rows.first;
  }
}