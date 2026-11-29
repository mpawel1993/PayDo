import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_providers.dart';
import '../../../core/state/clock_state.dart';
import '../data/sqlite_todo_repository.dart';
import '../domain/todo_repository.dart';
import 'todo_facade.dart';

final todoRepositoryProvider = FutureProvider<TodoRepository>(
  (ref) async => SqliteTodoRepository(await ref.watch(appDatabaseProvider.future), now: ref.watch(clockState)),
);

final todoFacadeProvider = FutureProvider<TodoFacade>(
  (ref) async => TodoFacade(await ref.watch(todoRepositoryProvider.future), ref.watch(clockState)),
);
