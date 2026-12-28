import 'package:cargo_system/app/app.dart';
import 'package:cargo_system/data/sqlite/sqlite_auth_repository.dart';
import 'package:cargo_system/data/sqlite/sqlite_cargo_repository.dart';
import 'package:cargo_system/domain/models/cargo.dart';
import 'package:cargo_system/domain/models/user.dart';
import 'package:cargo_system/domain/rules/cargo_rules.dart';
import 'package:cargo_system/presentation/screens/admin_home_screen.dart';
import 'package:cargo_system/presentation/screens/login_screen.dart';
import 'package:cargo_system/presentation/screens/user_home_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _bold = User(id: 'u1', name: 'Болд', phone: '88112233');
const _admin = User(id: 'a1', name: 'Админ', phone: '99999999', role: UserRole.admin);

class _FakeAuth implements SqliteAuthRepository {
  @override
  Future<User> login(String phone, String password) async =>
      password == 'secret1' ? _bold : throw const AuthException('Утас эсвэл нууц үг буруу');
  @override
  Future<User> register(String name, String phone, String password) async => _bold;
  @override
  Future<User?> me(String id) async => id == _admin.id ? _admin : _bold;
}

class _FakeCargo implements SqliteCargoRepository {
  Cargo cargo = Cargo(
    id: 'c1', userId: 'u1', trackCode: 'BAG881122', description: 'Цүнх',
    status: CargoStatus.atWarehouse, createdAt: DateTime(2026),
  );
  @override
  Future<List<Cargo>> getByUser(String userId) async => [cargo];
  @override
  Future<List<OwnedCargo>> getAll(User user) async => [(cargo: cargo, owner: _bold)];
  @override
  Future<List<CargoHistory>> getHistory(String cargoId) async => [];
  @override
  Future<int> setWeight(User user, String cargoId, double weight) async {
    final price = CargoRules.calculatePrice(weight);
    cargo = cargo.copyWith(weight: weight, price: price);
    return price;
  }
  @override
  Future<CargoHistory> changeStatus(User user, String cargoId, CargoStatus next) async {
    cargo = cargo.copyWith(status: next);
    return CargoHistory(cargoId: cargoId, status: next, changedAt: DateTime(2026));
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(WidgetTester tester, [Map<String, String> session = const {}]) async {
    FlutterSecureStorage.setMockInitialValues({...session});
    await tester.pumpWidget(CargoApp(authRepository: _FakeAuth(), cargoRepository: _FakeCargo()));
    await tester.pumpAndSettle();
  }

  testWidgets('буруу нууц үгэнд алдаа, зөв бол хэрэглэгчийн нүүр', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField).at(0), '88112233');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong11');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Утас эсвэл нууц үг буруу'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(UserHomeScreen), findsOneWidget);
  });
  testWidgets('router хэрэглэгчийг админы замаас буцаана', (tester) async {
    await open(tester, {'user_id': 'u1'});
    for (final path in ['/admin', '/admin/cargo/c1', '/login']) {
      GoRouter.of(tester.element(find.byType(UserHomeScreen))).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(UserHomeScreen), findsOneWidget);
      expect(find.byType(AdminHomeScreen), findsNothing);
    }
    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets('админ төлвөөр орж жин бүртгээд төлөв урагшлуулна', (tester) async {
    await open(tester, {'user_id': 'a1'});
    await tester.tap(find.text('Агуулахад ирсэн'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BAG881122'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '2,5');
    await tester.pump();
    expect(find.text('8000₮'), findsOneWidget);
    await tester.tap(find.text('«Тээвэрлэж байна» болгох'));
    await tester.pumpAndSettle();
    expect(find.text('Эхлээд жингээ хадгална уу'), findsOneWidget);
    await tester.tap(find.text('Жин хадгалах'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('«Тээвэрлэж байна» болгох'));
    await tester.pumpAndSettle();
    expect(find.text('«УБ-д ирсэн» болгох'), findsOneWidget);
  });
}
