import 'package:cargo_system/domain/id_generator.dart';
import 'package:cargo_system/domain/rules/cargo_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Үнэ', () {
    test('жинг тарифаар үржүүлнэ', () => expect(CargoRules.calculatePrice(2.5), 8000));
    test('бүхэл төгрөгт дугуйлна', () => expect(CargoRules.calculatePrice(1.2346), 3951));
    test('хамгийн багадаа 3000₮', () => expect(CargoRules.calculatePrice(0.5), 3000));
    test('буруу жинд алдаа шиднэ', () {
      expect(() => CargoRules.calculatePrice(0), throwsArgumentError);
      expect(() => CargoRules.calculatePrice(1000.1), throwsArgumentError);
    });
  });
  test('Жин 0-ээс их, 1000 кг хүртэл', () {
    expect(CargoRules.isValidWeight(0), false);
    expect(CargoRules.isValidWeight(1000), true);
    expect(CargoRules.isValidWeight(double.nan), false);
  });
  group('Төлөв', () {
    test('зөвхөн нэг алхам урагшилна', () {
      for (final from in CargoStatus.values) {
        for (final to in CargoStatus.values) {
          expect(CargoRules.canAdvance(from, to, weight: 1), to.index == from.index + 1);
        }
      }
    });
    test('жингүй ачааг тээвэрлэхгүй', () {
      expect(CargoRules.canAdvance(CargoStatus.atWarehouse, CargoStatus.transit), false);
    });
  });
  test('id давхцахгүй', () {
    expect({for (var i = 0; i < 1000; i++) newId()}.length, 1000);
  });
}
