import 'package:flutter_test/flutter_test.dart';
import 'package:koo/widgets/common.dart';

void main() {
  test('money groups thousands and keeps two decimals', () {
    expect(money(0), 'ETB 0.00');
    expect(money(10), 'ETB 10.00');
    expect(money(999.5), 'ETB 999.50');
    expect(money(1000), 'ETB 1,000.00');
    expect(money('22059'), 'ETB 22,059.00');
    expect(money(1234567.891), 'ETB 1,234,567.89');
  });

  test('money shows a minus sign for losses, not for rounded zero', () {
    expect(money(-1500), 'ETB -1,500.00');
    expect(money(-0.001), 'ETB 0.00');
  });

  test('money treats missing and invalid values as zero', () {
    expect(money(null), 'ETB 0.00');
    expect(money('abc'), 'ETB 0.00');
  });
}
