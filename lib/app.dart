import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/locator.dart';
import 'features/todo/bloc/todo_bloc.dart';
import 'features/todo/bloc/todo_event.dart';
import 'features/todo/ui/todo_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lean Architecture Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: BlocProvider(
        create: (context) => locator<TodoBloc>()..add(LoadTodos()),
        child: const TodoScreen(),
      ),
    );
  }
}
