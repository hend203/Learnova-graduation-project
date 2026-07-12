import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class CourseHistoryView extends StatefulWidget {
  const CourseHistoryView({super.key});

  @override
  State<CourseHistoryView> createState() => _CourseHistoryViewState();
}

class _CourseHistoryViewState extends State<CourseHistoryView> {
  List<CourseModel> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService().getRecentlyWatchedCourses();
      setState(() {
        items = data.map((e) => CourseModel.fromJson(e)).toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _deleteItem(String courseId) async {
    try {
      await ApiService().removeCourseFromHistory(courseId);
      setState(() {
        items.removeWhere((c) => c.id.toString() == courseId);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to remove course')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No course history yet',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final course = items[index];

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
                title: const Text('Remove Course'),
                content: Text('Remove "${course.title}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: AppColors.primaryStart),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => _deleteItem(course.id.toString()),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: course.thumbnail,
                width: 55.w,
                height: 55.h,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    Container(color: AppColors.greyBackground),
                errorWidget: (_, __, ___) =>
                    Icon(Icons.play_circle_outline, color: AppColors.grey),
              ),
            ),
            title: Text(
              course.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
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
