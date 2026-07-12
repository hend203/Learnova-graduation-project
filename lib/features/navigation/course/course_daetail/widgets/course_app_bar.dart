// lib/features/navigation/course/course_detail/widgets/course_app_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/bloc/course_favorites_bloc.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class CourseAppBar extends StatelessWidget implements PreferredSizeWidget {
  final CourseModel course;
  final VoidCallback? onFavoriteTap;

  const CourseAppBar({super.key, required this.course, this.onFavoriteTap});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        BlocBuilder<CourseFavoritesBloc, CourseFavoritesState>(
          builder: (context, state) {
            final isFavorite = state is CourseFavoritesLoaded
                ? state.favoriteIds.contains(course.id.toString())
                : course.isFavorite ?? false;

            // 🔥 تحديث الـ model زي الكتب
            course.isFavorite = isFavorite;

            return IconButton(
              padding: const EdgeInsets.only(right: 16),
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: AppColors.primaryStart,
              ),
              onPressed:
                  onFavoriteTap ??
                  () {
                    context.read<CourseFavoritesBloc>().add(
                      ToggleCourseFavorite(course.id.toString()),
                    );
                  },
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
