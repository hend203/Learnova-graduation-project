// lib/features/navigation/discover/widgets/discover_section_header.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class DiscoverSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const DiscoverSectionHeader({super.key, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(
              'See All',
              style: TextStyle(color: AppColors.primaryStart, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}
