import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/todo/domain/task_time.dart';
import 'package:paydo/features/todo/domain/todo_error.dart';
import 'package:paydo/features/todo/domain/todo_task.dart';

import '../../../support/builders/todo_task_builder.dart';

void main() {
  test('validateTitle() trims and rejects empty or too long titles', () {
    expect(TodoTask.validateTitle('  Gym '), 'Gym');
    expect(() => TodoTask.validateTitle('   '), throwsA(isA<EmptyTodoTitle>()));
    expect(TodoTask.validateTitle('x' * 80), hasLength(80));
    expect(() => TodoTask.validateTitle('x' * 81), throwsA(isA<TodoTitleTooLong>()));
  });

  test('withDone() and value equality', () {
    final task = TodoTaskBuilder().at(9, 0).build();
    expect(task.withDone(true).done, isTrue);
    expect(task.withDone(true), isNot(task));
    expect(task.withDone(true).withDone(false), task);
  });

  test('validateEndTime() allows no end, or an end after the start', () {
    expect(TodoTask.validateEndTime(null, null), isNull);
    expect(TodoTask.validateEndTime(TaskTime(10, 0), null), isNull);
    expect(TodoTask.validateEndTime(TaskTime(10, 0), TaskTime(11, 30)), TaskTime(11, 30));
    expect(() => TodoTask.validateEndTime(null, TaskTime(11, 0)), throwsA(isA<InvalidTimeRange>()));
    expect(() => TodoTask.validateEndTime(TaskTime(10, 0), TaskTime(10, 0)), throwsA(isA<InvalidTimeRange>()));
    expect(() => TodoTask.validateEndTime(TaskTime(10, 0), TaskTime(9, 0)), throwsA(isA<InvalidTimeRange>()));
  });

  test('the end time is part of equality and kept by withDone()', () {
    final task = TodoTaskBuilder().at(10, 0).until(11, 0).build();
    expect(task, isNot(TodoTaskBuilder().at(10, 0).build()));
    expect(task.withDone(true).endTime, TaskTime(11, 0));
  });

  test('validateDescription() trims, turns blank into none and rejects past 500 characters', () {
    expect(TodoTask.validateDescription(null), isNull);
    expect(TodoTask.validateDescription('   '), isNull);
    expect(TodoTask.validateDescription('  for the trip \n'), 'for the trip');
    expect(TodoTask.validateDescription('x' * 500), hasLength(500));
    expect(() => TodoTask.validateDescription('x' * 501), throwsA(isA<TodoDescriptionTooLong>()));
  });

  test('the description is part of equality and kept by withDone()', () {
    final task = TodoTaskBuilder().withDescription('why').build();
    expect(task, isNot(TodoTaskBuilder().build()));
    expect(task.withDone(true).description, 'why');
  });
}
