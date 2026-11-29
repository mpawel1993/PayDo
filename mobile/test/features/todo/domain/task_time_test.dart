import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';

void main() {
  test('accepts 00:00..23:59 and rejects the rest', () {
    expect(TaskTime(0, 0).minuteOfDay, 0);
    expect(TaskTime(23, 59).minuteOfDay, 23 * 60 + 59);
    for (final (h, m) in [(24, 0), (-1, 0), (12, 60), (12, -1)]) {
      expect(() => TaskTime(h, m), throwsA(isA<InvalidTaskTime>()), reason: '$h:$m');
    }
  });

  test('round-trips through the minute of the day', () {
    expect(TaskTime.fromMinuteOfDay(7 * 60 + 30), TaskTime(7, 30));
    expect(() => TaskTime.fromMinuteOfDay(24 * 60), throwsA(isA<InvalidTaskTime>()));
  });

  test('orders by the time of day', () {
    expect(TaskTime(7, 30).compareTo(TaskTime(18, 0)), lessThan(0));
    expect(TaskTime(7, 30), TaskTime(7, 30));
  });
}
