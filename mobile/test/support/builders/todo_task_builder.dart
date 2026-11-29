import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';

final class TodoTaskBuilder {
  int _id = 1;
  String _title = 'Buy coffee';
  CalendarDate _date = CalendarDate(2026, 11, 2);
  TaskTime? _time;
  TaskTime? _endTime;
  String? _description;
  Set<TaskReminder> _reminders = const {};
  bool _done = false;

  TodoTaskBuilder withId(int id) => this.._id = id;

  TodoTaskBuilder withTitle(String title) => this.._title = title;

  TodoTaskBuilder on(CalendarDate date) => this.._date = date;

  TodoTaskBuilder at(int hour, int minute) => this.._time = TaskTime(hour, minute);

  TodoTaskBuilder until(int hour, int minute) => this.._endTime = TaskTime(hour, minute);

  TodoTaskBuilder withDescription(String? description) => this.._description = description;

  TodoTaskBuilder withReminders(Set<TaskReminder> reminders) => this.._reminders = reminders;

  TodoTaskBuilder done() => this.._done = true;

  TodoTask build() => TodoTask(
    id: _id,
    title: _title,
    date: _date,
    time: _time,
    endTime: _endTime,
    description: _description,
    reminders: _reminders,
    done: _done,
  );
}
