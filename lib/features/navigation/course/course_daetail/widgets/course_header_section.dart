import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/views/course_reader_screen.dart'; // عدّلي المسار لو مختلف

class CourseHeaderSection extends StatelessWidget {
  final CourseModel course;

  const CourseHeaderSection({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: CachedNetworkImage(
            imageUrl: course.thumbnail,
            width: 120.w,
            height: 160.h,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.greyBackground),
            errorWidget: (_, __, ___) => Icon(
              Icons.play_circle_outline,
              size: 60.sp,
              color: AppColors.grey,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  course.categoryName ?? 'Category',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                course.instructorName ?? 'Instructor Unknown',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 8.h),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseReaderScreen(course: course),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryStart,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Start Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
