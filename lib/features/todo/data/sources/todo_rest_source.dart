import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/rest_client.dart';
import '../models/todo_model.dart';

abstract class TodoRestSource {
  Future<Either<Failure, List<TodoModel>>> getTodos();
  Future<Either<Failure, TodoModel>> createTodo(TodoModel todo);
  Future<Either<Failure, TodoModel>> updateTodo(TodoModel todo);
  Future<Either<Failure, bool>> deleteTodo(String id);
}

class TodoRestSourceImpl implements TodoRestSource {
  final RestClient _restClient;

  TodoRestSourceImpl(this._restClient);

  @override
  Future<Either<Failure, List<TodoModel>>> getTodos() async {
    final result = await _restClient.get('/todos');
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final List<dynamic> jsonList = response.data['data'];
          final todos =
              jsonList.map((json) => TodoModel.fromJson(json)).toList();
          return Right(todos);
        } catch (e) {
          return Left(ServerFailure('Failed to parse todos: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, TodoModel>> createTodo(TodoModel todo) async {
    final result = await _restClient.post('/todos', todo.toJson());
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final todoModel = TodoModel.fromJson(response.data['data']);
          return Right(todoModel);
        } catch (e) {
          return Left(ServerFailure('Failed to parse created todo: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, TodoModel>> updateTodo(TodoModel todo) async {
    final result = await _restClient.put('/todos/${todo.id}', todo.toJson());
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final todoModel = TodoModel.fromJson(response.data['data']);
          return Right(todoModel);
        } catch (e) {
          return Left(ServerFailure('Failed to parse updated todo: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, bool>> deleteTodo(String id) async {
    final result = await _restClient.delete('/todos/$id');
    return result.fold(
      (failure) => Left(failure),
      (response) => const Right(true),
    );
  }
}
