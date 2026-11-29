import 'package:flutter_test/flutter_test.dart';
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
}
