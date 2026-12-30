/// Money besides the salary that comes every month, such as the pay of somebody
/// else in the family.
library;

import 'calendar.dart';
import 'note_key.dart';

final class MonthlyIncome {
  const MonthlyIncome({
    required this.name,
    required this.amount,
    required this.dayOfMonth,
  });

  /// Can be empty. Two of the same name are the same one.
  final String name;
  final int amount;

  /// From 1 to 31. In a shorter month it is the last day.
  final int dayOfMonth;

  String get key => noteKey(name);

  /// What is damaged is left out.
  static List<MonthlyIncome> listFrom(Object? stored) => [
    if (stored is List)
      for (final one in stored)
        if (one
            case {
              'name': final String name,
              'amount': final int amount,
              'day': final int day,
            }
            when amount > 0 && day >= 1 && day <= 31)
          MonthlyIncome(name: name, amount: amount, dayOfMonth: day),
  ];

  Map<String, Object?> toStored() => {
    'name': name,
    'amount': amount,
    'day': dayOfMonth,
  };

  /// When it comes in [period].
  Day dayIn(Period period) {
    for (var day = period.start; day < period.end; day = day.addDays(1)) {
      if (day.day == dayOfMonth) return day;
    }
    return period.lastDay;
  }
}
