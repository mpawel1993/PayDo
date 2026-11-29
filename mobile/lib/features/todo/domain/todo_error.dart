sealed class TodoError implements Exception {
  const TodoError();
}

final class EmptyTodoTitle extends TodoError {
  const EmptyTodoTitle();
}

final class TodoTitleTooLong extends TodoError {
  const TodoTitleTooLong(this.maxLength);

  final int maxLength;
}

final class TodoDescriptionTooLong extends TodoError {
  const TodoDescriptionTooLong(this.maxLength);

  final int maxLength;
}

final class InvalidWeekday extends TodoError {
  const InvalidWeekday(this.weekday);

  final int weekday;
}

/// An end time without a start time, or not after it.
final class InvalidTimeRange extends TodoError {
  const InvalidTimeRange();
}

final class InvalidTaskTime extends TodoError {
  const InvalidTaskTime(this.hour, this.minute);

  final int hour;
  final int minute;
}

/// A done task is read-only until it is marked not done.
final class TaskAlreadyDone extends TodoError {
  const TaskAlreadyDone(this.id);

  final int id;
}
