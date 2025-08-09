import 'package:lean_architecture/features/todo/logic/todo.dart';

abstract class TodoEvent {}

class LoadTodos extends TodoEvent {
  final bool forceRefresh;
  LoadTodos({this.forceRefresh = false});
}

class AddTodo extends TodoEvent {
  final String title;
  final String description;

  AddTodo({required this.title, required this.description});
}

class UpdateTodo extends TodoEvent {
  final Todo todo;
  final String? title;
  final String? description;

  UpdateTodo({
    required this.todo,
    this.title,
    this.description,
  });
}

class ToggleTodoStatus extends TodoEvent {
  final Todo todo;
  ToggleTodoStatus(this.todo);
}

class DeleteTodo extends TodoEvent {
  final String id;
  DeleteTodo(this.id);
}
