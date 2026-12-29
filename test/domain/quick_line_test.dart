import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/quick_line.dart';

void main() {
  void reads(String line, int amount, String note) {
    test('"$line" is $amount for "$note"', () {
      expect(parseQuickLine(line), QuickLine(amount: amount, note: note));
    });
  }

  void hasNone(String line, {String? note}) {
    test('"$line" has no amount', () {
      expect(parseQuickLine(line), QuickLine(note: note ?? line));
    });
  }

  void isUnclear(String line) {
    test('"$line" is unclear and finds no amount', () {
      expect(parseQuickLine(line), QuickLine(note: line, isUnclear: true));
    });
  }

  group('any order', () {
    reads('chai 20', 2000, 'chai');
    reads('20 chai', 2000, 'chai');
    reads('  chai   20  ', 2000, 'chai');
    reads('Chai with Asha 20', 2000, 'Chai with Asha');
    reads('paid 20 to Ravi', 2000, 'paid to Ravi');
    reads('20 for chai', 2000, 'chai');
    reads('20', 2000, '');
    reads('chai - 20', 2000, 'chai');
    reads('chai: 20', 2000, 'chai');
    reads('chai:20', 2000, 'chai');
    reads('chai=20', 2000, 'chai');
    reads('chai, 20', 2000, 'chai');
    reads('chai (20)', 2000, 'chai');
    reads('chai 20!', 2000, 'chai');
    reads('chai\u00a020', 2000, 'chai');
  });

  group('currencies', () {
    reads('petrol ₹500', 50000, 'petrol');
    reads('petrol ₹ 500', 50000, 'petrol');
    reads('petrol 500₹', 50000, 'petrol');
    reads('petrol 500 ₹', 50000, 'petrol');
    reads('rs 1,250.50 shoes', 125050, 'shoes');
    reads('Rs. 500 petrol', 50000, 'petrol');
    reads('rs.500 petrol', 50000, 'petrol');
    reads('petrol Rs500', 50000, 'petrol');
    reads('petrol 500rs', 50000, 'petrol');
    reads('petrol 500 rs.', 50000, 'petrol');
    reads('petrol 500/-', 50000, 'petrol');
    reads('petrol ₹500/-', 50000, 'petrol');
    reads('petrol 500 rupees', 50000, 'petrol');
    reads('INR 500 petrol', 50000, 'petrol');
    reads(r'coffee $4.50', 450, 'coffee');
    reads('€4 coffee', 400, 'coffee');
  });

  test('a currency without a sign of its own', () {
    expect(
      parseQuickLine('iphone 15 CHF500', sign: 'CHF'),
      const QuickLine(amount: 50000, note: 'iphone 15'),
    );
    expect(
      quickLineOf(amount: 9000, note: '100 pipers', sign: 'kr'),
      '100 pipers kr90',
    );
  });

  group('decimals and groups', () {
    reads('milk 27.50', 2750, 'milk');
    reads('milk 27.5', 2750, 'milk');
    reads('milk 27,50', 2750, 'milk');
    reads('milk .50', 50, 'milk');
    reads('milk 27.', 2700, 'milk');
    reads('tv 1,00,000', 10000000, 'tv');
    reads('tv 100,000', 10000000, 'tv');
    isUnclear('milk 27.505');
    isUnclear('milk 1.2.3');

    test('follow the region', () {
      expect(
        parseQuickLine(
          'schuhe 1.250,50',
          decimalSeparator: ',',
          groupSeparator: '.',
        ),
        const QuickLine(amount: 125050, note: 'schuhe'),
      );
    });

    test('follow the currency', () {
      expect(
        parseQuickLine('ramen 900', exponent: 0),
        const QuickLine(amount: 900, note: 'ramen'),
      );
      expect(parseQuickLine('ramen 9.5', exponent: 0).isUnclear, isTrue);
      expect(parseQuickLine('rent 1.5k', exponent: 0).amount, 1500);
      expect(parseQuickLine('tea 1.250', exponent: 3).amount, 1250);
    });
  });

  group('large ones', () {
    reads('1.5k rent', 150000, 'rent');
    reads('rent 15K', 1500000, 'rent');
    reads('rent ₹15k', 1500000, 'rent');
    reads('rent 15 thousand', 1500000, 'rent');
    reads('rent 15 thousand rupees', 1500000, 'rent');
    reads('car 2 lakh', 20000000, 'car');
    reads('car 2.5lakh', 25000000, 'car');
    isUnclear('car 1 lakh 20 thousand');
    isUnclear('house 99999999999999999');
    // Litres or lakh.
    hasNone('1.5L rent');
  });

  group('digits of Indian languages', () {
    reads('चाय २०', 2000, 'चाय');
    reads('২০ চা', 2000, 'চা');
    reads('ਚਾਹ ੨੦', 2000, 'ਚਾਹ');
    reads('ચા ૨૦', 2000, 'ચા');
    reads('டீ ௨௦', 2000, 'டீ');
    reads('టీ ౨౦', 2000, 'టీ');
    reads('ಚಹಾ ೨೦', 2000, 'ಚಹಾ');
    reads('ചായ ൨൦', 2000, 'ചായ');
    reads('चाय रु २०', 2000, 'चाय');
    reads('चाय २० रुपये', 2000, 'चाय');
    reads('பால் ரூ. 27.50', 2750, 'பால்');
    reads('किराया १५ हज़ार', 1500000, 'किराया');
    reads('किराया १,२५०.५०', 125050, 'किराया');
    // What stays in the note keeps its digits.
    reads('२ इडली ६०', 6000, '२ इडली');
  });

  group('numbers that belong to the name', () {
    reads('7up 40', 4000, '7up');
    reads('40 7up', 4000, '7up');
    reads('7 up 40', 4000, '7 up');
    reads('2 idli 60', 6000, '2 idli');
    reads('60 for 2 idli', 6000, '2 idli');
    reads('3 pizza 2 coke 900', 90000, '3 pizza 2 coke');
    reads('rice 5 kg 300', 30000, 'rice 5 kg');
    reads('milk 500 ml 30', 3000, 'milk 500 ml');
    reads('milk 500ml 30', 3000, 'milk 500ml');
    reads('30 milk 500ml', 3000, 'milk 500ml');
    reads('covid-19 test 500', 50000, 'covid-19 test');
    reads('10:30 bus 60', 6000, '10:30 bus');
    reads('1/2 kg paneer 90', 9000, '1/2 kg paneer');
    reads('coke 0 40', 4000, 'coke 0');
    hasNone('7up');
    hasNone('milk 500 ml');
    hasNone('iphone15');
    hasNone('chai20');
    hasNone('20chai');
    hasNone('chai-20');
    hasNone('chai 0');
  });

  group('a currency decides', () {
    reads('100 pipers ₹90', 9000, '100 pipers');
    reads('iphone 15 ₹500', 50000, 'iphone 15');
    reads('₹90 for 100 pipers', 9000, '100 pipers');
    reads('2 idli rs 60 and vada', 6000, '2 idli and vada');
    reads('2 x 60 ₹120', 12000, '2 x 60');
    reads('2 ₹ 20 stamps', 2000, '2 stamps');
    isUnclear('chai ₹20 vada ₹30');
    isUnclear('2 rs 20');
  });

  group('no guess', () {
    isUnclear('100 pipers 90');
    isUnclear('60 idli 60');
    isUnclear('2 idli 60 and vada');
    isUnclear('chai 20 30');
    isUnclear('shoes 1 250');
    isUnclear('samosa 2 x 60');
    isUnclear('samosa 2x60');
    isUnclear('chai 20 + 30');
    isUnclear('chai 20+30');
    isUnclear('chai -20');
    isUnclear('chai 20 vada 12.345');
  });

  group('without a number', () {
    hasNone('chai');
    hasNone('');
    hasNone('   ', note: '');
    hasNone('rs');
    hasNone('₹');
  });

  test('an amount is never zero, less than zero or too large', () {
    for (final line in [
      'a 0', 'a -1', 'a 0.00', 'a ₹0', 'a ₹-5', 'a -₹5', //
      'a 999999999999999', 'a 99999999999 crore', 'a . 5 .', 'a ,,', '...',
      '₹₹20', '20-', '--20',
    ]) {
      final amount = parseQuickLine(line).amount;
      expect(amount == null || amount > 0 && amount <= 2000, isTrue);
    }
  });

  group('a line for what is there already', () {
    void makes(int amount, String note, String? line) =>
        test('$amount for "$note" is "$line"', () {
          expect(quickLineOf(amount: amount, note: note, sign: '₹'), line);
        });

    makes(2000, 'Chai', 'Chai 20');
    makes(2750, 'Milk', 'Milk 27.50');
    makes(2000, '', '20');
    makes(0, 'Petrol', 'Petrol ');
    makes(0, '', '');
    makes(4000, '7 up', '7 up 40');
    makes(9000, '100 pipers', '100 pipers ₹90');
    makes(125050, 'Room 12', 'Room 12 ₹1250.50');
    // It would read as an amount.
    makes(0, 'Goa 2027', null);
    makes(2000, 'gift ₹500', null);
  });

  test('digits are found in every language', () {
    expect(hasDigits('चाय २'), isTrue);
    expect(hasDigits('chai'), isFalse);
    expect(plainDigits('१२३ ४५६ ௭௮௯ ০'), '123 456 789 0');
  });
}
