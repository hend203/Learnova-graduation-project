import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_info_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookSummarySection extends StatelessWidget {
  final BookModel book;
  final String shortSummary;
  final bool hasMore;

  const BookSummarySection({
    super.key,
    required this.book,
    required this.shortSummary,
    required this.hasMore,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Book Summary',
              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
            ),
            if (hasMore)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookInfoScreen(book: book),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(color: AppColors.primaryStart),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16.sp,
                      color: AppColors.primaryStart,
                    ),
                  ],
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
