import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class CourseStatsSection extends StatelessWidget {
  final CourseModel course;

  const CourseStatsSection({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.star_rounded, color: Colors.amber, size: 22.sp),
            SizedBox(width: 6.w),
            Text(course.rating.toStringAsFixed(1) ?? '4.2'),
            SizedBox(width: 8.w),
            Text(
              '125 reviews',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Icon(Icons.people_outline_rounded, color: AppColors.textSecondary),
            SizedBox(width: 6.w),
            Text('${course.studentsCount ?? 0} students'),
            SizedBox(width: 24.w),
            Icon(Icons.access_time_rounded, color: AppColors.textSecondary),
            SizedBox(width: 6.w),
            const Text('1hr 30min'),
          ],
        ),
      ],
    );
  }
}
