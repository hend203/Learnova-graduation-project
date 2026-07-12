import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/review_bottom_sheet.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookStatsSection extends StatelessWidget {
  final BookModel book;

  const BookStatsSection({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _openReviews(context),
          child: Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber, size: 22.sp),
              SizedBox(width: 6.w),
              Text(book.rating?.toStringAsFixed(1) ?? '0.0'),
              SizedBox(width: 8.w),
              Text(
                'See all reviews',
                style: TextStyle(color: AppColors.primaryStart),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Icon(Icons.book_outlined, color: AppColors.textSecondary),
            SizedBox(width: 6.w),
            Text('${book.pageAmount ?? 0} pages'),
          ],
        ),
      ],
    );
  }

  void _openReviews(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReviewsBottomSheet(book: book),
    );
  }
}
