import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../logic/todo.dart';
import '../sources/todo_local_source.dart';
import '../sources/todo_rest_source.dart';
import '../mappers/todo_mapper.dart';
import 'todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalSource _localSource;
  final TodoRestSource _restSource;
  final TodoMapper _mapper;

  TodoRepositoryImpl({
    required TodoLocalSource localSource,
    required TodoRestSource restSource,
    required TodoMapper mapper,
  })  : _localSource = localSource,
        _restSource = restSource,
        _mapper = mapper;

  @override
  Future<Either<Failure, List<Todo>>> getTodos(
      {bool forceRefresh = false}) async {
    if (forceRefresh) {
      return await _getTodosFromRemoteAndCache();
    }

    // Try local first
    final localResult = await _localSource.getTodos();
    return await localResult.fold(
      (failure) => _getTodosFromRemoteAndCache(),
      (todos) async {
        if (todos.isEmpty) {
          return await _getTodosFromRemoteAndCache();
        }
        return Right(_mapper.toEntityList(todos));
      },
    );
  }

  Future<Either<Failure, List<Todo>>> _getTodosFromRemoteAndCache() async {
    final remoteResult = await _restSource.getTodos();
    return await remoteResult.fold(
      (failure) => Left(failure),
      (todos) async {
        // Cache the result
        await _localSource.saveTodos(todos);
        return Right(_mapper.toEntityList(todos));
      },
    );
  }

  @override
  Future<Either<Failure, Todo>> createTodo(Todo todo) async {
    final todoModel = _mapper.toModel(todo);
    final result = await _restSource.createTodo(todoModel);

    return await result.fold(
      (failure) => Left(failure),
      (createdTodo) async {
        // Cache the created todo
        await _localSource.saveTodo(createdTodo);
        return Right(_mapper.toEntity(createdTodo));
      },
    );
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    final todoModel = _mapper.toModel(todo);
    final result = await _restSource.updateTodo(todoModel);

    return await result.fold(
      (failure) => Left(failure),
      (updatedTodo) async {
        // Update local cache
        await _localSource.saveTodo(updatedTodo);
        return Right(_mapper.toEntity(updatedTodo));
      },
    );
  }

  @override
  Future<Either<Failure, bool>> deleteTodo(String id) async {
    final result = await _restSource.deleteTodo(id);

    return await result.fold(
      (failure) => Left(failure),
      (success) async {
        // Remove from local cache
        await _localSource.deleteTodo(id);
        return const Right(true);
      },
    );
  }
}
