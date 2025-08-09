import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/graphql_client.dart';
import '../models/todo_model.dart';

abstract class TodoGraphQLSource {
  Future<Either<Failure, List<TodoModel>>> getTodos();
  Future<Either<Failure, TodoModel>> createTodo(TodoModel todo);
  Future<Either<Failure, TodoModel>> updateTodo(TodoModel todo);
  Future<Either<Failure, bool>> deleteTodo(String id);
}

class TodoGraphQLSourceImpl implements TodoGraphQLSource {
  final GraphQLClient _graphqlClient;

  TodoGraphQLSourceImpl(this._graphqlClient);

  @override
  Future<Either<Failure, List<TodoModel>>> getTodos() async {
    const query = '''
      query GetTodos {
        todos {
          id
          title
          description
          is_completed
          created_at
          updated_at
        }
      }
    ''';

    final result = await _graphqlClient.query(query);
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final List<dynamic> jsonList = response.data['todos'];
          final todos =
              jsonList.map((json) => TodoModel.fromJson(json)).toList();
          return Right(todos);
        } catch (e) {
          return Left(ServerFailure('Failed to parse GraphQL todos: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, TodoModel>> createTodo(TodoModel todo) async {
    const mutation = '''
      mutation CreateTodo(\$input: TodoInput!) {
        createTodo(input: \$input) {
          id
          title
          description
          is_completed
          created_at
          updated_at
        }
      }
    ''';

    final variables = {
      'input': {
        'title': todo.title,
        'description': todo.description,
        'is_completed': todo.isCompleted,
      }
    };

    final result = await _graphqlClient.mutate(mutation, variables: variables);
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final todoModel = TodoModel.fromJson(response.data['createTodo']);
          return Right(todoModel);
        } catch (e) {
          return Left(
              ServerFailure('Failed to parse created GraphQL todo: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, TodoModel>> updateTodo(TodoModel todo) async {
    const mutation = '''
      mutation UpdateTodo(\$id: ID!, \$input: TodoInput!) {
        updateTodo(id: \$id, input: \$input) {
          id
          title
          description
          is_completed
          created_at
          updated_at
        }
      }
    ''';

    final variables = {
      'id': todo.id,
      'input': {
        'title': todo.title,
        'description': todo.description,
        'is_completed': todo.isCompleted,
      }
    };

    final result = await _graphqlClient.mutate(mutation, variables: variables);
    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final todoModel = TodoModel.fromJson(response.data['updateTodo']);
          return Right(todoModel);
        } catch (e) {
          return Left(
              ServerFailure('Failed to parse updated GraphQL todo: $e'));
        }
      },
    );
  }

  @override
  Future<Either<Failure, bool>> deleteTodo(String id) async {
    const mutation = '''
      mutation DeleteTodo(\$id: ID!) {
        deleteTodo(id: \$id)
      }
    ''';

    final variables = {'id': id};

    final result = await _graphqlClient.mutate(mutation, variables: variables);
    return result.fold(
      (failure) => Left(failure),
      (response) {
        final success = response.data['deleteTodo'] as bool;
        return Right(success);
      },
    );
  }
}
