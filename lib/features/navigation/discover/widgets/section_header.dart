// lib/features/navigation/discover/widgets/section_header.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String backgroundImage;
  final Color backgroundColor;
  final VoidCallback? onBack;
  final bool isAsset; // ← جديد

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.backgroundImage,
    this.backgroundColor = Colors.white,
    this.onBack,
    this.isAsset = false, // ← جديد
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Image
        SizedBox(
          height: 280.h,
          width: double.infinity,
          child: isAsset
              ? Image.asset(backgroundImage, fit: BoxFit.cover)
              : CachedNetworkImage(
                  imageUrl: backgroundImage,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: Colors.grey[800]),
                ),
        ),

        // باقي الكود زي ما هو من غير تغيير
        Container(
          height: 280.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.4),
                backgroundColor.withOpacity(0.0),
                backgroundColor,
              ],
              stops: const [0.0, 0.35, 0.7, 1.0],
            ),
          ),
        ),

        Positioned(
          top: 45.h,
          left: 16.w,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            onPressed: onBack ?? () => Navigator.pop(context),
          ),
        ),

        Positioned(
          bottom: 60.h,
          left: 24.w,
          right: 24.w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 15.5.sp,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
