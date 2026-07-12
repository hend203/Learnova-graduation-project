import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class HorizontalCourseList extends StatelessWidget {
  final List<CourseModel> courses;
  final String? title;

  const HorizontalCourseList({super.key, required this.courses, this.title});

  // accent color per index
  Color _accentColor(int index) {
    const colors = [
      Color(0xFF534AB7),
      Color(0xFF1D9E75),
      Color(0xFFD85A30),
      Color(0xFF993556),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              title!,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: 12.h),
        ],
        SizedBox(
          height: 210.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              final accent = _accentColor(index);

              return Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseDetailScreen(course: course),
                      ),
                    );
                  },
                  child: Container(
                    width: 130.w,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.15),
                        width: 0.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Thumbnail with top accent bar
                          Stack(
                            children: [
                              CachedNetworkImage(
                                imageUrl: course.thumbnail,
                                width: 130.w,
                                height: 140.h,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Container(color: AppColors.greyBackground),
                                errorWidget: (context, url, error) => Container(
                                  color: AppColors.greyBackground,
                                  child: Icon(
                                    Icons.school,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ),
                              // Top accent bar
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Container(height: 3.h, color: accent),
                              ),
                            ],
                          ),

                          // Info
                          Padding(
                            padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.title,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  course.instructorName ?? 'Author Unknown',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: AppColors.textPrimary.withOpacity(
                                      0.5,
                                    ),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
