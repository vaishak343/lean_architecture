import 'dart:convert';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/local_storage_service.dart';
import '../models/todo_model.dart';

abstract class TodoLocalSource {
  Future<Either<Failure, List<TodoModel>>> getTodos();
  Future<Either<Failure, TodoModel?>> getTodoById(String id);
  Future<Either<Failure, bool>> saveTodos(List<TodoModel> todos);
  Future<Either<Failure, bool>> saveTodo(TodoModel todo);
  Future<Either<Failure, bool>> deleteTodo(String id);
}

class TodoLocalSourceImpl implements TodoLocalSource {
  final LocalStorageService _storageService;
  static const String _todosKey = 'todos';

  TodoLocalSourceImpl(this._storageService);

  @override
  Future<Either<Failure, List<TodoModel>>> getTodos() async {
    final result = await _storageService.getString(_todosKey);
    return result.fold(
      (failure) => Left(failure),
      (jsonString) {
        if (jsonString == null) return const Right([]);
        try {
          final List<dynamic> jsonList = jsonDecode(jsonString);
          final todos =
              jsonList.map((json) => TodoModel.fromJson(json)).toList();
          return Right(todos);
        } catch (e) {
          return Left(CacheFailure('Failed to parse todos: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, TodoModel?>> getTodoById(String id) async {
    final todosResult = await getTodos();
    return todosResult.fold(
      (failure) => Left(failure),
      (todos) {
        try {
          final todo = todos.firstWhere((todo) => todo.id == id);
          return Right(todo);
        } catch (e) {
          return const Right(null);
        }
      },
    );
  }

  @override
  Future<Either<Failure, bool>> saveTodos(List<TodoModel> todos) async {
    try {
      final jsonString =
          jsonEncode(todos.map((todo) => todo.toJson()).toList());
      return await _storageService.setString(_todosKey, jsonString);
    } catch (e) {
      return Left(CacheFailure('Failed to save todos: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> saveTodo(TodoModel todo) async {
    final todosResult = await getTodos();
    return todosResult.fold(
      (failure) => Left(failure),
      (todos) async {
        final updatedTodos = List<TodoModel>.from(todos);
        final existingIndex = updatedTodos.indexWhere((t) => t.id == todo.id);

        if (existingIndex != -1) {
          updatedTodos[existingIndex] = todo;
        } else {
          updatedTodos.add(todo);
        }

        return await saveTodos(updatedTodos);
      },
    );
  }

  @override
  Future<Either<Failure, bool>> deleteTodo(String id) async {
    final todosResult = await getTodos();
    return todosResult.fold(
      (failure) => Left(failure),
      (todos) async {
        final updatedTodos = todos.where((todo) => todo.id != id).toList();
        return await saveTodos(updatedTodos);
      },
    );
  }
}
