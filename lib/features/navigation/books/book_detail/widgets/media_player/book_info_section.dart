// lib/features/navigation/home/media_player/widgets/book_info_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookInfoSection extends StatelessWidget {
  final String category;
  final String title;
  final String author;

  const BookInfoSection({
    super.key,
    required this.category,
    required this.title,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            category,
            style: TextStyle(color: Colors.white70, fontSize: 12.sp),
          ),
        ),
        SizedBox(height: 24.h),
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, color: Colors.white54, size: 16),
            SizedBox(width: 4.w),
            Text(
              author,
              style: TextStyle(color: Colors.white54, fontSize: 13.sp),
            ),
          ],
        ),
      ],
    );
  }
}
