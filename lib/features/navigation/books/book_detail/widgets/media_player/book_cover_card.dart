// lib/features/navigation/home/media_player/widgets/book_cover_card.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookCoverCard extends StatelessWidget {
  final String coverUrl;

  const BookCoverCard({super.key, required this.coverUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: CachedNetworkImage(
        imageUrl: coverUrl,
        width: 220.w,
        height: 260.h,
        fit: BoxFit.cover,
        placeholder: (_, __) =>
            Container(color: Colors.grey[800], width: 220.w, height: 260.h),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey[800],
          width: 220.w,
          height: 260.h,
          child: const Icon(Icons.book, color: Colors.white54, size: 60),
        ),
      ),
    );
  }
}
