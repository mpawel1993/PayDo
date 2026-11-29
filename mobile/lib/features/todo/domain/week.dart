import '../../../core/time/calendar_date.dart';

/// Monday..Sunday.
final class Week implements Comparable<Week> {
  const Week._(this.monday);

  factory Week.of(CalendarDate date) => Week._(date.addDays(1 - date.weekday));

  final CalendarDate monday;

  CalendarDate get sunday => monday.addDays(6);

  List<CalendarDate> get days => [for (var d = 0; d < 7; d++) monday.addDays(d)];

  int get key => monday.key;

  Week addWeeks(int weeks) => Week._(monday.addDays(weeks * 7));

  // UTC midnights have no DST gaps, so the difference is a whole number of weeks.
  int weeksUntil(Week other) => (other.monday.toUtcMillis() - monday.toUtcMillis()) ~/ Duration.millisecondsPerDay ~/ 7;

  bool contains(CalendarDate date) => !date.isBefore(monday) && !date.isAfter(sunday);

  bool isBefore(Week other) => compareTo(other) < 0;

  bool isAfter(Week other) => compareTo(other) > 0;

  @override
  int compareTo(Week other) => monday.compareTo(other.monday);

  @override
  bool operator ==(Object other) => other is Week && other.monday == monday;

  @override
  int get hashCode => monday.hashCode;

  @override
  String toString() => 'Week(${monday.year}-${monday.month}-${monday.day})';
}
