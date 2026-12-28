import 'package:flutter/foundation.dart';

import '../data/firebase/firestore_sync.dart';
import '../data/sqlite/sqlite_cargo_repository.dart';
import '../domain/models/cargo.dart';
import '../domain/models/user.dart';
import '../domain/rules/cargo_rules.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repository, [this._sync]);
  final SqliteCargoRepository _repository;
  final FirestoreSync? _sync;
  List<OwnedCargo> _items = [];
  bool _isLoading = false;
  String? _error;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get total => _items.length;
  int countOf(CargoStatus status) => _items.where((i) => i.cargo.status == status).length;
  OwnedCargo? findById(String id) => _items.where((i) => i.cargo.id == id).firstOrNull;
  Future<List<CargoHistory>> getHistory(String cargoId) => _repository.getHistory(cargoId);

  List<OwnedCargo> search(String query, {CargoStatus? status}) {
    final text = query.trim().toUpperCase();
    return _items.where((i) {
      final matchesStatus = status == null || i.cargo.status == status;
      return matchesStatus && (i.cargo.trackCode.contains(text) || i.owner.phone.contains(text));
    }).toList();
  }
  Future<void> load(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repository.getAll(user);
    } catch (e) {
      _error = 'Ачааны жагсаалтыг уншиж чадсангүй';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<String?> setWeight(User user, String cargoId, double weight) => _save(user, () async {
    final price = await _repository.setWeight(user, cargoId, weight);
    _sync?.setWeight(cargoId, weight, price);
  });
  Future<String?> changeStatus(User user, String cargoId, CargoStatus next) => _save(user, () async {
    final history = await _repository.changeStatus(user, cargoId, next);
    _sync?.changeStatus(history);
  });

  Future<String?> _save(User user, Future<void> Function() action) async {
    try {
      await action();
    } on CargoException catch (e) {
      return e.message;
    } catch (e) {
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
    await load(user);
    return null;
  }
}
