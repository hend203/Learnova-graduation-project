import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class YouMightAlsoLike extends StatelessWidget {
  const YouMightAlsoLike({super.key, required this.recommended});

  final List<CourseModel> recommended;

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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: List.generate(recommended.length, (index) {
          final course = recommended[index];
          final accent = _accentColor(index);

          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CourseDetailScreen(course: course),
                  ),
                );
              },
              child: Container(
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
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        // Left accent bar
                        Container(width: 3.w, color: accent),

                        // Thumbnail
                        ClipRRect(
                          child: CachedNetworkImage(
                            imageUrl: course.thumbnail,
                            width: 64.w,
                            height: 64.h,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 64.w,
                              height: 64.h,
                              color: AppColors.greyBackground,
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 64.w,
                              height: 64.h,
                              color: AppColors.greyBackground,
                              child: Icon(
                                Icons.school,
                                color: AppColors.grey,
                                size: 24.sp,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 12.w),

                        // Text info
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  course.title,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  course.instructorName ?? 'Author Unknown',
                                  style: TextStyle(
                                    fontSize: 11.sp,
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
                        ),

                        // Chevron
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textPrimary.withOpacity(0.3),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
