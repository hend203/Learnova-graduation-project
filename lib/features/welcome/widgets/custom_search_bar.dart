import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback? onSearch;
  final ValueChanged<String>? onChanged;

  const CustomSearchBar({
    super.key,
    required this.searchController,
    this.onSearch,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.grey.shade300, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch?.call(),
                style: TextStyle(fontSize: 15.sp, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Search ...',
                  hintStyle: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 15.sp,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
                ),
              ),
            ),
            GestureDetector(
              onTap: onSearch,
              child: Container(
                width: 50.w,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10.r),
                    bottomRight: Radius.circular(10.r),
                    bottomLeft: Radius.circular(30.r),
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 26.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
