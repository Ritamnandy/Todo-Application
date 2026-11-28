import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/widgets/todo_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/fake_todo_service.dart';

void main() {
  testWidgets('todo metadata wraps without overflowing a narrow card', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final todo = Todo(
      id: 'todo-1',
      title: 'Task',
      priority: TodoPriority.high,
      status: TodoStatus.pending,
      dueDate: DateTime(2026, 11, 29),
      dueTime: '18:00',
      createdAt: DateTime(2026, 11, 28),
      updatedAt: DateTime(2026, 11, 28),
      userId: 'user-1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => TodoProvider(todoService: FakeTodoService()),
          child: Scaffold(
            body: ListView(children: [TodoItem(todo: todo)]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
