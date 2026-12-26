import 'package:sqflite/sqflite.dart';

import '../../domain/models/cargo.dart';
import '../../domain/rules/cargo_rules.dart';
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
  Future<void> insert(Cargo cargo) async{
    await _checkTrackCode(cargo);
    final history = CargoHistory(
      cargoId: cargo.id, status: cargo.status, changedAt: cargo.createdAt,
    );
    await _db.transaction((txn) async{
      await txn.insert('cargos', cargo.toMap());
      await txn.insert('cargo_history', history.toMap());
    });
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