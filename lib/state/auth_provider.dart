import 'package:flutter/foundation.dart';

import '../data/firebase/firestore_sync.dart';
import '../data/session_storage.dart';
import '../data/sqlite/sqlite_auth_repository.dart';
import '../domain/models/user.dart';

class AuthProvider extends ChangeNotifier{
  AuthProvider(this._repository, this._storage, [this._sync]);
  final SqliteAuthRepository _repository;
  final SessionStorage _storage;
  final FirestoreSync? _sync;
  User? _user;
  bool _isLoading = false;
  bool _isRestoring = true;
  String? _error;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => user?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  bool get isRestoring => _isRestoring;
  String? get error => _error;

  Future<bool> login(String phone, String password) async{
    _isLoading = true;
    _error = null;
    notifyListeners();
    try{
      final user = await _repository.login(phone.trim(),password);
      await _storage.write(user.id);
      _sync?.signIn(user, password);
      _user = user;
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Алдаа гарлаа. Дахин оролдоно уу';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<bool> register(String name, String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await _repository.register(name.trim(), phone.trim(), password);
      await _storage.write(user.id);
      _sync?.signIn(user, password);
      _user = user;
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Алдаа гарлаа. Дахин оролдоно уу';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> restore() async {
    try {
      final saved = await _storage.read();
      if (saved != null) _user = await _repository.me(saved);
    } catch (e) {
      _user = null;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }
  Future<void> logout() async{
    _user = null;
    notifyListeners();
    _sync?.signOut();
    await _storage.clear();
  }
  void clearError(){
    _error = null;
    notifyListeners();
  }
}