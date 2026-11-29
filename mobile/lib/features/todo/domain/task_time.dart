import 'todo_error.dart';

/// Optional time of a task, minute precision, local wall clock.
final class TaskTime implements Comparable<TaskTime> {
  const TaskTime._(this.hour, this.minute);

  factory TaskTime(int hour, int minute) {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) throw InvalidTaskTime(hour, minute);
    return TaskTime._(hour, minute);
  }

  factory TaskTime.fromMinuteOfDay(int minutes) =>
      minutes < 0 || minutes >= 24 * 60 ? throw InvalidTaskTime(minutes ~/ 60, minutes % 60) : TaskTime._(minutes ~/ 60, minutes % 60);

  final int hour;
  final int minute;

  int get minuteOfDay => hour * 60 + minute;

  @override
  int compareTo(TaskTime other) => minuteOfDay.compareTo(other.minuteOfDay);

  @override
  bool operator ==(Object other) => other is TaskTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'TaskTime($hour:$minute)';
}
