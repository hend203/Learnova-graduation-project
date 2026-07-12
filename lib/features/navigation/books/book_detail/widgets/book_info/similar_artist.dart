import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_detail/models/similar_artist_model%20.dart';

class SimilarArtist extends StatelessWidget {
  final List<SimilarArtistModel> similarAuthors;
  final Function(SimilarArtistModel)? onArtistTap; // nullable

  const SimilarArtist({
    super.key,
    required this.similarAuthors,
    this.onArtistTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: similarAuthors.length,
        itemBuilder: (context, index) {
          final artist = similarAuthors[index];

          return GestureDetector(
            onTap: () {
              onArtistTap?.call(artist); // ← الحل الأنظف (null-aware)
            },
            child: Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40.r,
                    backgroundColor: AppColors.primaryStart.withOpacity(0.2),
                    backgroundImage: artist.image.isNotEmpty
                        ? NetworkImage(artist.image)
                        : null,
                    child: artist.image.isEmpty
                        ? Text(
                            artist.name.isNotEmpty
                                ? artist.name.substring(0, 1)
                                : '?',
                            style: TextStyle(
                              fontSize: 28.sp,
                              color: AppColors.primaryStart,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    artist.name,
                    style: TextStyle(fontSize: 12.sp),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
