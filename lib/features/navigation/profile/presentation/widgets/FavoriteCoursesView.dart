// lib/features/navigation/profile/presentation/widgets/FavoriteCoursesView.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class FavoriteCoursesView extends StatefulWidget {
  const FavoriteCoursesView({super.key});

  @override
  State<FavoriteCoursesView> createState() => _FavoriteCoursesViewState();
}

class _FavoriteCoursesViewState extends State<FavoriteCoursesView> {
  List<CourseModel> courses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final data = await ApiService().getFavoriteCourses();
      setState(() {
        courses = data.map((e) => CourseModel.fromJson(e)).toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _removeFromFavorites(String courseId) async {
    try {
      await ApiService().toggleCourseFavorite(courseId);
      setState(() {
        courses.removeWhere((c) => c.id.toString() == courseId);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove from favorites')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (courses.isEmpty) {
      return const Center(
        child: Text(
          'No favorite courses yet',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];

        return Dismissible(
          key: Key(course.id.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            color: AppColors.primaryStart,
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 20.w),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Remove Favorite'),
                content: Text('Remove "${course.title}" from favorites?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => _removeFromFavorites(course.id.toString()),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: course.thumbnail,
                width: 55.w,
                height: 55.h,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: AppColors.greyBackground),
                errorWidget: (context, url, error) =>
                    Icon(Icons.play_circle_outline, color: AppColors.grey),
              ),
            ),
            title: Text(course.title),
            subtitle: Text(course.instructorName ?? ''),
            trailing: const Icon(Icons.more_vert),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailScreen(course: course),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
