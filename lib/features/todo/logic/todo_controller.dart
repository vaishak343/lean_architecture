import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import '../data/repositories/todo_repository.dart';
import 'todo.dart';

class TodoController {
  final TodoRepository _repository;

  TodoController(this._repository);

  Future<Either<Failure, List<Todo>>> getAllTodos(
      {bool forceRefresh = false}) async {
    return await _repository.getTodos(forceRefresh: forceRefresh);
  }

  Future<Either<Failure, Todo>> addTodo({
    required String title,
    required String description,
  }) async {
    final todo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    return await _repository.createTodo(todo);
  }

  Future<Either<Failure, Todo>> toggleTodoStatus(Todo todo) async {
    final updatedTodo = todo.copyWith(
      isCompleted: !todo.isCompleted,
      updatedAt: DateTime.now(),
    );

    return await _repository.updateTodo(updatedTodo);
  }

  Future<Either<Failure, Todo>> updateTodo({
    required Todo todo,
    String? title,
    String? description,
  }) async {
    final updatedTodo = todo.copyWith(
      title: title,
      description: description,
      updatedAt: DateTime.now(),
    );

    return await _repository.updateTodo(updatedTodo);
  }

  Future<Either<Failure, bool>> removeTodo(String id) async {
    return await _repository.deleteTodo(id);
  }
}
