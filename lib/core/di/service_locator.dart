import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:learnova/core/services/auth_services.dart';
import 'package:learnova/features/navigation/books/data/repos/books_repo_impl.dart';
import 'package:learnova/features/navigation/books/domain/repos/books_repo.dart';
import 'package:learnova/features/navigation/books/presentation/cubits/books_cubit.dart';
import 'package:learnova/features/setting/presentation/cubit/setting_cubit.dart';

 
final GetIt getIt = GetIt.instance;
 
void setupServiceLocator() {
  // ─── Dio ────────────────────────────────────
  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://localhost:8000',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
 
    // ─── Interceptors (Token + Logging) ─────
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // أضف الـ token لو موجود
          // final token = SharedPreferences...;
          // options.headers['Authorization'] = 'Bearer $token';
          return handler.next(options);
        },
        onError: (error, handler) {
          return handler.next(error);
        },
      ),
    );
 
    return dio;
  });
 
  // ─── Repos ──────────────────────────────────
  getIt.registerLazySingleton<BooksRepo>(
    () => BooksRepoImpl(getIt<Dio>()),
  );
 
  // ─── Cubits (Factory - يتعمل instance جديد كل مرة) ──
  getIt.registerFactory<BooksCubit>(
    () => BooksCubit(getIt<BooksRepo>()),
  );
  getIt.registerLazySingleton<SettingsCubit>(
  () => SettingsCubit()..loadLanguage(),
);
getIt.registerLazySingleton<AuthService>(
  () => AuthService(),
);
}
 
