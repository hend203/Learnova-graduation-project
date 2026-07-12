// lib/features/navigation/course/course_daetail/widgets/lesson_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/views/course_reader_screen.dart';

class LessonsList extends StatelessWidget {
  const LessonsList({super.key, required this.course});
  final CourseModel course;

  @override
  Widget build(BuildContext context) {
    final lessons = course.lessons ?? [];

    if (lessons.isEmpty) {
      return const Center(child: Text('No lessons available'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lessons.length, // ← العدد الحقيقي
      itemBuilder: (context, index) {
        final lesson = lessons[index]; // ← الداتا الحقيقية

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.play_circle_fill_rounded,
            color: AppColors.primaryStart,
            size: 36.sp,
          ),
          title: Text(
            lesson.title, // ← من الـ API
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${(lesson.durationSeconds ?? 0) ~/ 60} minutes', // ← من الـ API
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          trailing: Text(
            'Watch',
            style: TextStyle(
              color: AppColors.primaryStart,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () async {
            print('📌 courseId: ${course.id}, lessonId: ${lesson.id}');

            await ApiService().updateCourseProgress(
              courseId: course.id.toString(),
              lessonId: lesson.id.toString(), // ← الـ id الحقيقي
              position: 0,
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CourseReaderScreen(
                  course: course,
                  initialLessonIndex: index,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
