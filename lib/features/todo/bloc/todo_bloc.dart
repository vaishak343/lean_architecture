import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/todo_controller.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoController _controller;

  TodoBloc(this._controller) : super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<ToggleTodoStatus>(_onToggleTodoStatus);
    on<DeleteTodo>(_onDeleteTodo);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());

    final result =
        await _controller.getAllTodos(forceRefresh: event.forceRefresh);
    result.fold(
      (failure) => emit(TodoError(failure)),
      (todos) => emit(TodoLoaded(todos)),
    );
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoaded) {
      emit(TodoLoading());

      final result = await _controller.addTodo(
        title: event.title,
        description: event.description,
      );

      result.fold(
        (failure) => emit(TodoError(failure)),
        (newTodo) {
          final updatedTodos = [...currentState.todos, newTodo];
          emit(TodoLoaded(updatedTodos));
        },
      );
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoaded) {
      emit(TodoLoading());

      final result = await _controller.updateTodo(
        todo: event.todo,
        title: event.title,
        description: event.description,
      );

      result.fold(
        (failure) => emit(TodoError(failure)),
        (updatedTodo) {
          final updatedTodos = currentState.todos.map((todo) {
            return todo.id == updatedTodo.id ? updatedTodo : todo;
          }).toList();
          emit(TodoLoaded(updatedTodos));
        },
      );
    }
  }

  Future<void> _onToggleTodoStatus(
      ToggleTodoStatus event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoaded) {
      emit(TodoLoading());

      final result = await _controller.toggleTodoStatus(event.todo);

      result.fold(
        (failure) => emit(TodoError(failure)),
        (updatedTodo) {
          final updatedTodos = currentState.todos.map((todo) {
            return todo.id == updatedTodo.id ? updatedTodo : todo;
          }).toList();
          emit(TodoLoaded(updatedTodos));
        },
      );
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodoLoaded) {
      emit(TodoLoading());

      final result = await _controller.removeTodo(event.id);

      result.fold(
        (failure) => emit(TodoError(failure)),
        (_) {
          final updatedTodos =
              currentState.todos.where((todo) => todo.id != event.id).toList();
          emit(TodoLoaded(updatedTodos));
        },
      );
    }
  }
}
