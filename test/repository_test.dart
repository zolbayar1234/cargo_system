import 'package:cargo_system/data/sqlite/app_database.dart';
import 'package:cargo_system/data/sqlite/sqlite_auth_repository.dart';
import 'package:cargo_system/data/sqlite/sqlite_cargo_repository.dart';
import 'package:cargo_system/domain/models/cargo.dart';
import 'package:cargo_system/domain/models/user.dart';
import 'package:cargo_system/domain/rules/cargo_rules.dart';
import 'package:cargo_system/state/admin_provider.dart';
import 'package:cargo_system/state/user_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late SqliteAuthRepository auth;
  late SqliteCargoRepository repository;
  late User admin, bold, saraa;
  late Cargo cargo;
  final throwsCargo = throwsA(isA<CargoException>());

  setUp(() async {
    sqfliteFfiInit();
    db = await openAppDatabase(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    auth = SqliteAuthRepository(db);
    repository = SqliteCargoRepository(db);
    admin = await auth.login(adminPhone, adminPassword);
    bold = await auth.register('Болд', '88112233', 'secret1');
    saraa = await auth.register('Сараа', '99001122', 'secret2');
    cargo = Cargo(id: 'c1', userId: bold.id, trackCode: 'BAG881122', description: 'Цүнх', createdAt: DateTime(2026));
    await repository.insert(cargo);
  });
  tearDown(() => db.close());

  test('бүртгүүлсэн хүн үргэлж хэрэглэгч ролетой', () => expect(bold.isAdmin, false));
  test('нууц үг ил текстээр хадгалагдахгүй', () async {
    expect((await db.query('users')).toString().contains('secret1'), false);
  });
  test('давхар утас, буруу нууц үгэнд алдаа', () async {
    await expectLater(auth.register('Бат', '88112233', 'secret3'), throwsA(isA<AuthException>()));
    await expectLater(auth.login('88112233', 'wrong11'), throwsA(isA<AuthException>()));
  });
  test('давхар трак кодод алдаа', () async {
    final copy = Cargo(id: 'c2', userId: saraa.id, trackCode: 'BAG881122', description: 'x', createdAt: DateTime(2026));
    await expectLater(repository.insert(copy), throwsCargo);
  });
  test('эрх: хэрэглэгч админы үйлдэл хийж чадахгүй', () async {
    await expectLater(repository.getAll(bold), throwsCargo);
    await expectLater(repository.setWeight(bold, 'c1', 1), throwsCargo);
    await expectLater(repository.changeStatus(bold, 'c1', CargoStatus.atWarehouse), throwsCargo);
  });
  test('эрх: бусдын ачааг харах, засах, устгах боломжгүй', () async {
    final stolen = Cargo(id: 'c1', userId: saraa.id, trackCode: 'NEWCODE11', description: 'x', createdAt: DateTime(2026));
    expect(await repository.getByUser(saraa.id), isEmpty);
    await expectLater(repository.update(stolen), throwsCargo);
    await expectLater(repository.delete(stolen), throwsCargo);
  });
  test('бүртгүүлснээс олгох хүртэлх бүтэн урсгал', () async {
    await expectLater(repository.setWeight(admin, 'c1', 2.5), throwsCargo);
    await expectLater(repository.changeStatus(admin, 'c1', CargoStatus.transit), throwsCargo);
    await repository.changeStatus(admin, 'c1', CargoStatus.atWarehouse);
    await expectLater(repository.delete(cargo), throwsCargo);
    await expectLater(repository.changeStatus(admin, 'c1', CargoStatus.transit), throwsCargo);
    expect(await repository.setWeight(admin, 'c1', 2.5), 8000);
    final provider = UserProvider(repository);
    await provider.load(bold.id);
    expect(provider.totalUnpaid, 8000);
    for (final status in CargoStatus.values.skip(2)) {
      await repository.changeStatus(admin, 'c1', status);
    }
    final history = await repository.getHistory('c1');
    expect(history.map((h) => h.status), CargoStatus.values);
    await provider.load(bold.id);
    expect(provider.totalUnpaid, 0);
  });
  test('админ трак код, утсаар хайж, төлвөөр шүүнэ', () async {
    await repository.insert(Cargo(id: 'c2', userId: saraa.id, trackCode: 'TOY778899', description: 'x', createdAt: DateTime(2026)));
    final provider = AdminProvider(repository);
    await provider.load(admin);
    expect(await provider.changeStatus(admin, 'c2', CargoStatus.atWarehouse), null);
    expect([provider.total, provider.countOf(CargoStatus.registered)], [2, 1]);
    expect(provider.search('toy').single.owner.name, 'Сараа');
    expect(provider.search('8811').single.cargo.id, 'c1');
    expect(provider.search('', status: CargoStatus.atWarehouse).single.cargo.id, 'c2');
  });
}
