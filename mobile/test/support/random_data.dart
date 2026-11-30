import 'dart:math';

import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/core/time/year_month.dart';

/// Seed of the randomised tests: `flutter test --dart-define=SEED=123` replays a failure; 0 (default) = the fixed default seeds.
const testSeed = int.fromEnvironment('SEED');

/// Iterations per property; raise with `--dart-define=RUNS=5000` for a longer soak.
const propertyRuns = int.fromEnvironment('RUNS', defaultValue: 300);

/// [testSeed] when given, else [fallback], so every run is reproducible.
Random seededRandom([int fallback = 42]) => Random(testSeed == 0 ? fallback : testSeed);

extension RandomData on Random {
  T pick<T>(List<T> values) => values[nextInt(values.length)];

  bool chance(double p) => nextDouble() < p;

  int between(int min, int max) => min + nextInt(max - min + 1);

  /// A real calendar day 1970..2100.
  CalendarDate date({int fromYear = 1970, int toYear = 2100}) {
    final base = CalendarDate(fromYear, 1, 1);
    return base.addDays(
      nextInt(
        CalendarDate(toYear, 12, 31).toUtcMillis() ~/ Duration.millisecondsPerDay - base.toUtcMillis() ~/ Duration.millisecondsPerDay + 1,
      ),
    );
  }

  YearMonth yearMonth() => YearMonth(between(1970, 2100), between(1, 12));

  /// Mostly ordinary names, sometimes blank, padded, unicode, emoji or longer than any limit.
  String name({int maxLength = 80}) => switch (nextInt(10)) {
    0 => pick(['', ' ', '   ', '\t']),
    1 => '  ${word()}  ',
    2 => pick(['Zażółć gęślą jaźń', 'Ölwechsel', '日本語', '🛒🥛', 'á', 'O\'Reilly "quote"', r'$1 \n %s']),
    3 => 'x' * between(maxLength - 1, maxLength + 2),
    _ => [for (var i = between(1, 3); i > 0; i--) word()].join(' '),
  };

  String word() => pick(['Milk', 'Oil', 'Gym', 'Rent', 'Prąd', 'Woda', 'Bricks', 'Car', 'Chleb', 'Internet', 'Spotkanie']);
}
