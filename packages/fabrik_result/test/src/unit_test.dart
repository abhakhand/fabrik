import 'package:fabrik_result/fabrik_result.dart';
import 'package:test/test.dart';

void main() {
  test('unit represents a singleton value with stable identity', () {
    expect(unit.toString(), 'unit');
    expect(unit, const Unit());
  });

  test('non-const Unit instances are equal to unit', () {
    // ignore: prefer_const_constructors
    final other = Unit();
    expect(other, unit);
    expect(other.hashCode, unit.hashCode);
    expect(Right<String, Unit>(other), Right<String, Unit>(unit));
  });
}
