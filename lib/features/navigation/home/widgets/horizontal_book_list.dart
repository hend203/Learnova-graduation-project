import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class HorizontalBookList extends StatelessWidget {
  final List<BookModel> books;
  final String? title; // اختياري، لو عايزة عنوان فوق الليست

  const HorizontalBookList({super.key, required this.books, this.title});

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
          height: 200.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDetailScreen(book: book),
                      ),
                    );
                  },
                  child: SizedBox(
                    width: 130.w,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: CachedNetworkImage(
                            imageUrl: book.cover,
                            width: 130.w,
                            height: 150.h,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: AppColors.greyBackground),
                            errorWidget: (context, url, error) =>
                                Icon(Icons.book, color: AppColors.grey),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          book.title,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          book.author ?? 'Author Unknown',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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
