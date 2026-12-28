import 'package:flutter/foundation.dart';

import '../data/firebase/firestore_sync.dart';
import '../data/sqlite/sqlite_cargo_repository.dart';
import '../domain/id_generator.dart';
import '../domain/models/cargo.dart';
import '../domain/rules/cargo_rules.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._repository, [this._sync]);
  final SqliteCargoRepository _repository;
  final FirestoreSync? _sync;
  List<Cargo> _cargos = [];
  bool _isLoading = false;
  String? _error;
  List<Cargo> get cargos => List.unmodifiable(_cargos);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalUnpaid => _cargos
      .where((c) => c.status != CargoStatus.delivered)
      .fold(0, (sum, c) => sum + (c.price ?? 0));
  Cargo? findById(String id) => _cargos.where((c) => c.id == id).firstOrNull;
  Future<List<CargoHistory>> getHistory(String cargoId) => _repository.getHistory(cargoId);

  Future<void> load(String userId) async {
    _cargos = [];
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _cargos = await _repository.getByUser(userId);
    } catch (e) {
      _error = 'Ачааны жагсаалтыг уншиж чадсангүй';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<String?> add(String userId, String trackCode, String description) {
    final now = DateTime.now();
    final cargo = Cargo(
      id: newId(), userId: userId, createdAt: now,
      trackCode: trackCode.trim().toUpperCase(), description: description.trim(),
    );
    return _save(userId, () async {
      final history = await _repository.insert(cargo);
      _sync?.addCargo(cargo, history);
    });
  }
  Future<String?> update(Cargo cargo, String trackCode, String description) {
    final updated = cargo.copyWith(
      trackCode: trackCode.trim().toUpperCase(), description: description.trim(),
    );
    return _save(cargo.userId, () async {
      await _repository.update(updated);
      _sync?.updateCargo(updated);
    });
  }
  Future<String?> delete(Cargo cargo) => _save(cargo.userId, () async {
    await _repository.delete(cargo);
    _sync?.deleteCargo(cargo.id);
  });

  Future<String?> _save(String userId, Future<void> Function() action) async {
    try {
      await action();
    } on CargoException catch (e) {
      return e.message;
    } catch (e) {
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
    await load(userId);
    return null;
  }
}
