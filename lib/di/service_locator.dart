
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

import '../network/dio_provider.dart';
import '../network/api_client.dart';
import '../services/local_storage_service.dart';
import '../services/book_cache_service.dart';
import '../views/task_management/data/datasources/task_local_datasource.dart';
import '../views/task_management/data/datasources/task_remote_datasource.dart';
import '../views/task_management/data/repositories/task_repository_impl.dart';
import '../views/task_management/domain/repositories/task_repository.dart';
import '../views/task_management/domain/usecases/complete_routine.dart';
import '../views/task_management/domain/usecases/get_routines.dart';
import '../views/task_management/domain/usecases/get_tasks.dart';
import '../views/task_management/domain/usecases/update_task.dart';
import '../views/task_management/domain/usecases/delete_task_usecase.dart'; // Add this import
import '../views/task_management/presentation/cubit/task_cubit.dart';

final sl = GetIt.instance;

void init() async {
 final token = await LocalStorageService.getTokenFromPrefs();
 // LocalStorageService.clearUserAndTokenFromPrefs();
 // Core services
 sl.registerLazySingleton<Dio>(() => DioProvider.create(token));
 sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<Dio>()));
 
 // Cache services
 sl.registerLazySingleton<BookCacheService>(() => BookCacheService());

 sl.registerLazySingleton<TaskRemoteDataSource>(
      () => TaskRemoteDataSourceImpl(sl<ApiClient>()),
 );
 sl.registerLazySingleton<TaskLocalDataSource>(
      () => TaskLocalDataSourceImpl(),
 );
 sl.registerLazySingleton<TaskRepository>(
      () => TaskRepositoryImpl(sl(), sl()),
 );

 // Use cases registration
 sl.registerLazySingleton<GetTasks>(() => GetTasks(sl()));
 sl.registerLazySingleton<UpdateTask>(() => UpdateTask(sl()));
 sl.registerLazySingleton<DeleteTask>(() => DeleteTask(sl()));
 sl.registerLazySingleton<GetRoutines>(() => GetRoutines(sl()));
 sl.registerLazySingleton<CompleteRoutine>(() => CompleteRoutine(sl()));

 // Cubit registration - now with all 5 dependencies
 sl.registerFactory(() => TaskCubit(
  sl<GetTasks>(),
  sl<UpdateTask>(),
  sl<DeleteTask>(),
  sl<GetRoutines>(),
  sl<CompleteRoutine>(),
 ));
 
 // Initialize cache service
 await _initializeCacheService();
}

/// Initialize cache service on app startup
Future<void> _initializeCacheService() async {
 try {
   final cacheService = sl<BookCacheService>();
   await cacheService.initialize();
   
   // Clear expired cache entries
   await cacheService.clearExpiredCache();
 } catch (e) {
   // Log error but don't block app initialization
   print('Failed to initialize cache service: $e');
 }
}