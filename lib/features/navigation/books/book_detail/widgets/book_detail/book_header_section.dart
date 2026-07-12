import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/book_reader/view/book_reader_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookHeaderSection extends StatelessWidget {
  final BookModel book;

  const BookHeaderSection({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: CachedNetworkImage(
            imageUrl: book.cover,
            width: 120.w,
            height: 160.h,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.greyBackground),
            errorWidget: (_, __, ___) =>
                Icon(Icons.book, size: 60.sp, color: AppColors.grey),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  book.category ?? 'Category',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                book.author ?? 'Author Unknown',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 8.h),
              ElevatedButton(
                onPressed: () async {
                  await ApiService().logListen(book.id);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookReaderScreen(book: book),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryStart,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Read Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
