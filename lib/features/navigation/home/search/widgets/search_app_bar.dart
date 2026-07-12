// lib/features/navigation/home/search/widgets/search_app_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class SearchAppBar extends StatelessWidget {
  final VoidCallback onBack;

  const SearchAppBar({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              size: 28.sp,
              color: AppColors.textPrimary,
            ),
            onPressed: onBack,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Search',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
