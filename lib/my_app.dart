import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_bloc.dart';
import 'package:learnova/features/navigation/course/bloc/course_favorites_bloc.dart';
import 'package:learnova/features/navigation/course/play_course/bloc/course_player_bloc.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/search/cubit/recent_books_cubit.dart';
// غيري المسار لو مختلف

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<MiniPlayerBloc>(create: (_) => MiniPlayerBloc()),
            BlocProvider(create: (_) => FavoritesBloc()..add(LoadFavorites())),
            BlocProvider(
              create: (_) => CourseFavoritesBloc()..add(LoadCourseFavorites()),
            ),
            BlocProvider(create: (_) => RecentBooksCubit()),
            BlocProvider(create: (_) => CoursePlayerBloc()),
          ],
          child: MaterialApp.router(
            title: 'Learnova',
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.getRouter(initialRoute),
            theme: ThemeData(
              useMaterial3: true,
              colorScheme:
                  ColorScheme.fromSeed(
                    seedColor: AppColors.primaryStart,
                  ).copyWith(
                    primary: AppColors.primaryStart,
                    secondary: Colors.orange,
                  ),
            ),
            builder: (context, child) {
              return child ?? const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }
}
