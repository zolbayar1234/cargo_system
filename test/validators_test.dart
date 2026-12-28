import 'package:cargo_system/domain/rules/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас 8 оронтой, 6–9-өөр эхэлнэ', () {
    expect(validatePhone('88112233'), null);
    for (final value in ['', '58112233', '8811223', '881122334', '8811223a']) {
      expect(validatePhone(value), isNotNull, reason: value);
    }
  });
  test('нууц үг 6-аас доошгүй тэмдэгт', () {
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), null);
  });
  test('трак код 8–20 латин үсэг, тоо', () {
    expect(validateTrackCode('abcd1234'), null);
    for (final value in ['', 'ABC1234', 'A' * 21, 'ABCD-1234', 'АБВГ1234']) {
      expect(validateTrackCode(value), isNotNull, reason: value);
    }
  });
  test('жин тоо байна, таслал зөвшөөрнө', () {
    expect(validateWeight('2,5'), null);
    for (final value in ['', 'abc', '0', '-1', '1001']) {
      expect(validateWeight(value), isNotNull, reason: value);
    }
  });
}
