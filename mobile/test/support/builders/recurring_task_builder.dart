import 'package:paydo/core/time/calendar_date.dart';
import 'package:paydo/features/todo/domain/recurring_task.dart';
import 'package:paydo/features/todo/domain/task_reminder.dart';
import 'package:paydo/features/todo/domain/task_time.dart';

final class RecurringTaskBuilder {
  int _id = 1;
  String _title = 'Gym';
  int _weekday = DateTime.monday;
  TaskTime? _time;
  TaskTime? _endTime;
  String? _description;
  Set<TaskReminder> _reminders = const {};
  CalendarDate _startDate = CalendarDate(2026, 1, 5);
  CalendarDate? _endDate;

  RecurringTaskBuilder withId(int id) => this.._id = id;

  RecurringTaskBuilder withTitle(String title) => this.._title = title;

  RecurringTaskBuilder onWeekday(int weekday) => this.._weekday = weekday;

  RecurringTaskBuilder at(int hour, int minute) => this.._time = TaskTime(hour, minute);

  RecurringTaskBuilder until(int hour, int minute) => this.._endTime = TaskTime(hour, minute);

  RecurringTaskBuilder withDescription(String? description) => this.._description = description;

  RecurringTaskBuilder withReminders(Set<TaskReminder> reminders) => this.._reminders = reminders;

  RecurringTaskBuilder startingOn(CalendarDate date) => this.._startDate = date;

  RecurringTaskBuilder endingOn(CalendarDate date) => this.._endDate = date;

  RecurringTask build() => RecurringTask(
    id: _id,
    title: _title,
    weekday: _weekday,
    time: _time,
    endTime: _endTime,
    description: _description,
    reminders: _reminders,
    startDate: _startDate,
    endDate: _endDate,
  );
}
