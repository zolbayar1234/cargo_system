import 'package:sqflite/sqflite.dart';

import '../../domain/models/cargo.dart';
import '../../domain/models/user.dart';
import '../../domain/rules/cargo_rules.dart';
typedef OwnedCargo = ({Cargo cargo, User owner});
class CargoException implements Exception{
  final String message;
  const CargoException(this.message);
}
class SqliteCargoRepository{
  SqliteCargoRepository(this._db);
  final Database _db;
  Future<List<Cargo>> getByUser(String userId) async{
    final rows = await _db.query(
      'cargos', where: "user_id = ?", whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Cargo.fromMap).toList();
  }
  Future<List<CargoHistory>> getHistory(String cargoId) async{
    final rows = await _db.query(
      'cargo_history', where: 'cargo_id = ?', whereArgs: [cargoId], orderBy: 'id',
    );
    return rows.map(CargoHistory.fromMap).toList();
  }
  Future<CargoHistory> insert(Cargo cargo) async{
    await _checkTrackCode(cargo);
    final history = CargoHistory(
      cargoId: cargo.id, status: cargo.status, changedAt: cargo.createdAt,
    );
    await _db.transaction((txn) async{
      await txn.insert('cargos', cargo.toMap());
      await txn.insert('cargo_history', history.toMap());
    });
    return history;
  }
  Future<void> update(Cargo cargo) async{
    await _checkTrackCode(cargo);
    final count = await _db.update(
      'cargos',
      {'track_code': cargo.trackCode, 'description': cargo.description},
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [cargo.id, cargo.userId, CargoStatus.registered.name],
    );
    if (count == 0) throw const CargoException('Энэ ачааг засах боломжгүй');
  }
  Future<void> delete(Cargo cargo) async{
    final count = await _db.delete(
      'cargos', where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [cargo.id, cargo.userId, CargoStatus.registered.name],
    );
    if(count==0) throw const CargoException('Энэ ачааг устгах боломжгүй.');
  }
  Future<List<OwnedCargo>> getAll(User user) async{
    _checkAdmin(user);
    final rows = await _db.rawQuery('''
      SELECT cargos.*, users.name AS owner_name, users.phone AS owner_phone
      FROM cargos JOIN users ON users.id = cargos.user_id
      ORDER BY cargos.created_at DESC''');
    return [
      for (final row in rows) (
        cargo: Cargo.fromMap(row),
        owner: User(
          id: row['user_id'] as String, name: row['owner_name'] as String, phone: row['owner_phone'] as String,
        ),
      ),
    ];
  }
  Future<int> setWeight(User user, String cargoId, double weight) async{
    _checkAdmin(user);
    if(!CargoRules.isValidWeight(weight)) throw const CargoException('Жин 0-ээс их, 1000 кг хүртэл байна');
    final price = CargoRules.calculatePrice(weight);
    final count = await _db.update(
      'cargos', {'weight': weight, 'price': price},
      where: 'id = ? AND status = ?', whereArgs: [cargoId, CargoStatus.atWarehouse.name],
    );
    if(count == 0) throw const CargoException('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
    return price;
  }
  Future<CargoHistory> changeStatus(User user, String cargoId, CargoStatus next) async{
    _checkAdmin(user);
    return _db.transaction((txn) async{
      final rows = await txn.query('cargos', where: 'id = ?', whereArgs: [cargoId]);
      if(rows.isEmpty) throw const CargoException('Ачаа олдсонгүй');
      final cargo = Cargo.fromMap(rows.first);
      if(!CargoRules.canAdvance(cargo.status, next, weight: cargo.weight)){
        throw const CargoException('Төлөвийг зөвхөн нэг алхам урагшлуулна. Жингүй ачааг тээвэрлэхгүй');
      }
      final history = CargoHistory(cargoId: cargoId, status: next, changedAt: DateTime.now());
      await txn.update('cargos', {'status': next.name}, where: 'id = ?', whereArgs: [cargoId]);
      await txn.insert('cargo_history', history.toMap());
      return history;
    });
  }
  void _checkAdmin(User user){
    if(!user.isAdmin) throw const CargoException('Зөвхөн админ хийх эрхтэй');
  }
  Future<void> _checkTrackCode(Cargo cargo) async{
    final rows = await _db.query(
      'cargos',where:'track_code = ? AND id != ?',
      whereArgs: [cargo.trackCode, cargo.id],
    );
    if(rows.isNotEmpty){
      throw const CargoException('Код бүртгэлтэй байна.');
    }
  }
}