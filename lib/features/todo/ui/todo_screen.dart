import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clean Architecture Demo'),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoLoaded) {
            return ListView.builder(
              itemCount: state.todos.length,
              itemBuilder: (context, index) {
                final todo = state.todos[index];
                return ListTile(
                  title: Text(todo.title),
                  subtitle: Text(todo.description),
                  trailing: Checkbox(
                    value: todo.isCompleted,
                    onChanged: (_) {
                      context.read<TodoBloc>().add(ToggleTodoStatus(todo));
                    },
                  ),
                );
              },
            );
          } else if (state is TodoError) {
            return Center(
              child: Text(
                  'Error: ${TodoErrorHandler.getErrorMessage(state.failure)}'),
            );
          }
          return const Center(child: Text('No todos found'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new todo - in real app would open a form
          context.read<TodoBloc>().add(AddTodo(
                title: 'New Todo ${DateTime.now().millisecondsSinceEpoch}',
                description: 'Description for new todo',
              ));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
