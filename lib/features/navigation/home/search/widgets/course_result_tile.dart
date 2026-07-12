// lib/features/navigation/home/search/widgets/course_result_tile.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class CourseResultTile extends StatelessWidget {
  final String thumbnail;
  final String title;
  final String? instructorName;
  final String? categoryName;
  final double? rating;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const CourseResultTile({
    super.key,
    required this.thumbnail,
    required this.title,
    this.instructorName,
    this.categoryName,
    this.rating,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: thumbnail,
                width: 70.w,
                height: 90.h,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: AppColors.greyBackground),
                errorWidget: (context, url, error) => Icon(
                  Icons.play_circle_outline,
                  color: AppColors.grey,
                  size: 40.sp,
                ),
              ),
            ),
            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),

                  if (instructorName != null)
                    Text(
                      instructorName!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  SizedBox(height: 6.h),

                  if (rating != null)
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14.sp,
                          color: Colors.amber,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          rating!.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16.sp,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
