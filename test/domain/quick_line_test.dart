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
    reads('dinner for 4 people 500', 50000, 'dinner for 4 people');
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
    hasNone('milk 5 kg');
    hasNone('दूध 2 लीटर');
    hasNone('ಹಾಲು 2 ಲೀಟರ್');
  });

  group('a currency decides', () {
    reads('100 pipers ₹90', 9000, '100 pipers');
    reads('iphone 15 ₹500', 50000, 'iphone 15');
    reads('₹500 iphone 15', 50000, 'iphone 15');
    reads('₹90 for 100 pipers', 9000, '100 pipers');
    reads('2 idli rs 60 and vada', 6000, '2 idli and vada');
    reads('2 ₹20 stamps', 2000, '2 stamps');
    reads('thousand island ₹20', 2000, 'thousand island');
    isUnclear('2 ₹ 20 stamps');
    isUnclear('2 x 60 ₹120');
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

  group('never a wrong amount in silence', () {
    for (final line in [
      // Another number touches the one with the currency.
      'shoes ₹1 250', 'shoes 1 250 rs', 'loyer 1 250 ₹', 'rs 5 thousand 500', //
      'rent ₹1 lakh 20 thousand', 'rent 1 lakh 20 thousand',
      'rent ₹1 lakh 20000', 'shoes ₹ 1 250', '₹20 10%', 'chai 5 rs 50 paise',
      // Sums and lists.
      'chai ₹20 + 30', 'chai ₹20+30', 'chai ₹20 x 3', '3 chai x ₹20',
      '3 chai x 20', '3 chai x20', '3 chai @20', '3 chai @ 20', '2x 20 chai',
      'chai 20 - 30', 'chai ₹20 to 30', 'chai 20 and 30',
      'chai 20 vada 30', 'chai 20, vada 30', 'shoes 500 less 50',
      '500 - 50 shoes', '500 + 18% gst', '₹500 + 18% gst',
      '1/2 kg paneer @ 90',
      // For one piece.
      'chai ₹20 each', '3 chai 20 each', 'rice ₹50/kg', 'rice 50/kg',
      'rice 50 rs/kg', 'rice ₹50 per kg', '3 kg rice ₹50/kg',
      // Where the price may be the number that belongs to a name.
      '3 chai20', '3 chai-20', '20 chai 2', '100 pipers 90', 'iphone 15 500',
      'flat 302 rent 500', '24 mantra atta 250',
      // Parts of numbers.
      'chai 50 paise', 'chai 50p', 'rent 5 1/2', 'rent 5½', '1½ kg rice 90',
      '2 and a half lakh car', 'car 2 lakh crore', 'car 5 hundred thousand',
      'two hundred 20', 'डेढ़ हज़ार 500', '₹2 and half lakh',
      // Minus.
      'chai ₹-5', 'chai -₹5', 'chai −20',
      // Other currencies.
      'hotel €80', r'coffee $4.50', '80 euro hotel', 'hotel 80 EUR',
      'hotel usd 80', 'hotel USD80', 'taxi 20 dirhams', 'pounds 20',
      'hotel £80', '৳20 চা', r'US$20 lunch', r'₹₹20 chai',
      // Too many decimals.
      'chai ₹20.505', 'chai ₹1.2.3',
    ]) {
      isUnclear(line);
    }

    hasNone('chai 20-30');
    hasNone('chai 20-');
    hasNone('20 pounds rice');

    test('in any language', () {
      for (final line in [
        'जूते ₹१ २५०',
        'किराया १ लाख २० हज़ार',
        'चाय २० और ३०',
        'चाय २० वडा ३०',
        'चाय ५० पैसे',
        'চা ₹২০ + ৩০',
        'ভাড়া ১ লাখ ২০ হাজার',
        'চা ২০ আর ৩০',
        'ચા ₹૧ ૨૫૦',
        'ભાડું ૧ લાખ ૨૦ હજાર',
        'ચા ૨૦ અને ૩૦',
        'ਚਾਹ ₹੧ ੨੫੦',
        'ਕਿਰਾਇਆ ੧ ਲੱਖ ੨੦ ਹਜ਼ਾਰ',
        'ਚਾਹ ੨੦ ਅਤੇ ੩੦',
        'டீ ₹௧ ௨௫௦',
        'வாடகை 1 லட்சம் 20 ஆயிரம்',
        'டீ 20 மற்றும் 30',
        'టీ ₹౧ ౨౫౦',
        'అద్దె 1 లక్ష 20 వేలు',
        'టీ 20 మరియు 30',
        'ಚಹಾ ₹೧ ೨೫೦',
        'ಬಾಡಿಗೆ 1 ಲಕ್ಷ 20 ಸಾವಿರ',
        'ಚಹಾ 20 ಮತ್ತು 30',
        'ചായ ₹൧ ൨൫൦',
        'വാടക 1 ലക്ഷം 20 ആയിരം',
        'ചായ 20 വട 30',
        'चहा २० आणि ३०',
        'भाडे १ लाख २० हजार',
        'चहा ३ प्रत्येक २०',
      ]) {
        final read = parseQuickLine(line);
        expect(read.amount, isNull, reason: line);
        expect(read.isUnclear, isTrue, reason: line);
      }
    });
  });

  group('words for large numbers', () {
    reads('car 2 cr', 2000000000, 'car');
    reads('car ₹2cr', 2000000000, 'car');
    reads('shoes 2 hundred', 20000, 'shoes');
    reads('shoes 2 sau', 20000, 'shoes');
    for (final (line, amount) in [
      // One sign, and a letter with its dot.
      ('किराया १५ ह\u091C\u093Cार', 1500000), //
      ('किराया १५ ह\u095Bार', 1500000),
      ('किराया १५ हजार', 1500000),
      ('गाड़ी २ लाख', 20000000), ('घर २ करोड़', 2000000000),
      ('जूते ५ सौ', 50000), ('ভাড়া ১৫ হাজার', 1500000),
      ('জুতো ৫ শো', 50000), ('ভাড়া ২ লাখ', 20000000),
      ('ભાડું ૧૫ હજાર', 1500000), ('ઘર ૨ કરોડ', 2000000000),
      ('ਕਿਰਾਇਆ ੧੫ ਹ\u0A5Bਾਰ', 1500000), ('ਕਿਰਾਇਆ ੧੫ ਹ\u0A1C\u0A3Cਾਰ', 1500000),
      ('ਘਰ ੨ ਕਰੋੜ', 2000000000), ('வாடகை 15 ஆயிரம்', 1500000),
      ('வீடு 2 கோடி', 2000000000), ('అద్దె 15 వేలు', 1500000),
      ('ఇల్లు 2 కోట్లు', 2000000000), ('ಬಾಡಿಗೆ 15 ಸಾವಿರ', 1500000),
      ('ಮನೆ 2 ಕೋಟಿ', 2000000000), ('വാടക 15 ആയിരം', 1500000),
      ('വീട് 2 കോടി', 2000000000), ('भाडे १५ हजार रुपये', 1500000),
      ('घर २ कोटी', 2000000000),
    ]) {
      test('$line is $amount', () {
        expect(parseQuickLine(line).amount, amount);
      });
    }
  });

  group('the own currency of every language', () {
    for (final line in [
      'चाय २० रुपये', 'चहा २० रुपये', 'চা ২০ টাকা', 'ચા ૨૦ રૂપિયા', //
      'ਚਾਹ ੨੦ ਰੁਪਏ', 'டீ 20 ரூபாய்', 'టీ 20 రూపాయలు', 'ಚಹಾ 20 ರೂಪಾಯಿ',
      'ചായ 20 രൂപ', 'चाय रु. २०', 'டீ ரூ.20', 'టీ రూ.20', 'ಚಹಾ ರೂ.20',
      'ચા રૂ.20',
    ]) {
      test('$line is 20', () {
        expect(parseQuickLine(line).amount, 2000);
        // Not in another one.
        expect(
          parseQuickLine(line, currency: 'EUR', sign: '€').isUnclear,
          isTrue,
        );
      });
    }
  });

  group('elsewhere', () {
    QuickLine france(String line) => parseQuickLine(
      line,
      currency: 'EUR',
      sign: '€',
      decimalSeparator: ',',
      groupSeparator: '\u202F',
    );

    test('groups with a space belong together beside the currency', () {
      for (final line in [
        'loyer 1 250 €', 'loyer 1\u202F250 €', 'loyer 1\u00A0250 €', //
        'loyer €1 250', 'loyer 1 250,00 euros', 'loyer 1\u202F250',
      ]) {
        expect(
          france(line),
          const QuickLine(amount: 125000, note: 'loyer'),
          reason: line,
        );
      }
      expect(france('maison 1 250 000 €').amount, 125000000);
      // Without it, this could be a telephone.
      expect(france('iphone 15 500').isUnclear, isTrue);
      expect(france('loyer 1 25 €').isUnclear, isTrue);
      expect(france('chai ₹20').isUnclear, isTrue);
    });

    test('dollars have many owners', () {
      QuickLine at(String line, String currency, String sign) =>
          parseQuickLine(line, currency: currency, sign: sign);
      expect(at(r'coffee $4.50', 'USD', r'$').amount, 450);
      expect(at('coffee 4.50 dollars', 'CAD', r'$').amount, 450);
      expect(at(r'coffee US$4.50', 'USD', r'US$').amount, 450);
      expect(at(r'coffee $4.50', 'USD', r'US$').amount, 450);
      expect(at('coffee 4 usd', 'CAD', r'$').isUnclear, isTrue);
      expect(at('coffee 4 cad', 'CAD', r'$').amount, 400);
      expect(at('coffee 4 pounds', 'GBP', '£').amount, 400);
      expect(at('coffee 50p', 'GBP', '£').isUnclear, isTrue);
      expect(at('coffee rs 20', 'USD', r'$').isUnclear, isTrue);
      expect(at('coffee AED 20', 'AED', 'AED').amount, 2000);
      expect(at('coffee 20 kr', 'SEK', 'kr').amount, 2000);
    });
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
    makes(3000, 'chai 20 vada', 'chai 20 vada ₹30');
    // It would read as an amount.
    makes(0, 'Goa 2027', null);
    makes(2000, 'gift ₹500', null);
  });

  test('digits are found in every language', () {
    expect(hasDigits('चाय २'), isTrue);
    expect(hasDigits('chai'), isFalse);
  });
}
