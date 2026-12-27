import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/category_look.dart';
import 'package:spendlight/ui/icons.dart';

void main() {
  test('a clear word in the name of a bill chooses its icon', () {
    AppIcon icon(String name) => billIcon(name, builtIn: 'utilities');
    expect(icon('Internet'), AppIcon.wifi);
    expect(icon('Home Wi-Fi'), AppIcon.wifi);
    expect(icon('Wi-Fi bill 2'), AppIcon.wifi);
    expect(icon('Electricity'), AppIcon.bolt);
    // Only whole words count.
    expect(icon('Cartoon club'), AppIcon.bolt);
    expect(billIcon('Car loan', builtIn: 'loans'), AppIcon.car);
    expect(billIcon('', builtIn: 'loans'), AppIcon.bank);
  });

  test('an icon someone chose for the category counts more', () {
    expect(billIcon('Internet', icon: 'work'), AppIcon.briefcase);
  });
}
