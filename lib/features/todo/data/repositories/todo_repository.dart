import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../logic/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos({bool forceRefresh = false});
  Future<Either<Failure, Todo>> createTodo(Todo todo);
  Future<Either<Failure, Todo>> updateTodo(Todo todo);
  Future<Either<Failure, bool>> deleteTodo(String id);
}
