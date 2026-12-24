import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class PasswordHasher {
  static String generateSalt(){
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }
  static String hash(String password, String salt){
    return sha256.convert(utf8.encode('$salt$password')).toString();
  }
  static bool verify(String password, String salt, String savedHash){ 
    return hash(password,salt) == savedHash;
  }
}