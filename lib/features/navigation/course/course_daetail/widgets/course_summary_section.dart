import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/course_info/views/course_info_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class CourseSummarySection extends StatelessWidget {
  final CourseModel course;
  final String shortSummary;
  final bool hasMore;

  const CourseSummarySection({
    super.key,
    required this.course,
    required this.shortSummary,
    required this.hasMore,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Course Summary',
              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
            ),
            if (hasMore)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseInfoScreen(course: course),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(color: AppColors.primaryStart),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16.sp,
                      color: AppColors.primaryStart,
                    ),
                  ],
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
