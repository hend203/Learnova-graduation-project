// lib/features/navigation/course/course_detail/widgets/similar_instructor.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/course_info/models/similar_instructor_model.dart';

class SimilarInstructor extends StatelessWidget {
  final List<SimilarInstructorModel> similarInstructors;
  final Function(SimilarInstructorModel)? onInstructorTap;

  const SimilarInstructor({
    super.key,
    required this.similarInstructors,
    this.onInstructorTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: similarInstructors.length,
        itemBuilder: (context, index) {
          final instructor = similarInstructors[index];

          return GestureDetector(
            onTap: () {
              onInstructorTap?.call(instructor);
            },
            child: Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40.r,
                    backgroundColor: AppColors.primaryStart.withOpacity(0.2),
                    backgroundImage: instructor.image.isNotEmpty
                        ? NetworkImage(instructor.image)
                        : null,
                    child: instructor.image.isEmpty
                        ? Text(
                            instructor.name.isNotEmpty
                                ? instructor.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 28.sp,
                              color: AppColors.primaryStart,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    instructor.name,
                    style: TextStyle(fontSize: 12.sp),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    instructor.role,
                    style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}