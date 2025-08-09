import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/local_storage_service.dart';
import '../services/rest_client.dart';
import '../../features/todo/data/sources/todo_local_source.dart';
import '../../features/todo/data/sources/todo_rest_source.dart';
import '../../features/todo/data/repositories/todo_repository.dart';
import '../../features/todo/data/repositories/todo_repository_impl.dart';
import '../../features/todo/data/mappers/todo_mapper.dart';
import '../../features/todo/logic/todo_controller.dart';
import '../../features/todo/bloc/todo_bloc.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  // External dependencies
  final sharedPrefs = await SharedPreferences.getInstance();
  locator.registerSingleton<SharedPreferences>(sharedPrefs);

  final dio = Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
  ));
  locator.registerSingleton<Dio>(dio);

  // Core services
  locator.registerLazySingleton<LocalStorageService>(
    () => SharedPrefsService(locator<SharedPreferences>()),
  );

  locator.registerLazySingleton<RestClient>(
    () => DioRestClient(locator<Dio>()),
  );

  // Todo feature
  locator.registerLazySingleton<TodoLocalSource>(
    () => TodoLocalSourceImpl(locator<LocalStorageService>()),
  );

  locator.registerLazySingleton<TodoRestSource>(
    () => TodoRestSourceImpl(locator<RestClient>()),
  );

  locator.registerLazySingleton<TodoMapper>(
    () => TodoMapper(),
  );

  locator.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      localSource: locator<TodoLocalSource>(),
      restSource: locator<TodoRestSource>(),
      mapper: locator<TodoMapper>(),
    ),
  );

  locator.registerLazySingleton<TodoController>(
    () => TodoController(locator<TodoRepository>()),
  );

  locator.registerFactory<TodoBloc>(
    () => TodoBloc(locator<TodoController>()),
  );
}
