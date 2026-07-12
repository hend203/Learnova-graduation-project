import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class ReaderAppBar extends StatelessWidget {
  final bool isVisible;
  final String title;
  final double zoom;

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;

  const ReaderAppBar({
    super.key,
    required this.isVisible,
    required this.title,
    required this.zoom,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 250),
      offset: isVisible ? Offset.zero : const Offset(0, -1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: isVisible ? 1 : 0,
        child: AppBar(
          backgroundColor: AppColors.white.withOpacity(0.95),
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryStart,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.remove,
                color: AppColors.primaryStart,
              ),
              onPressed: onZoomOut,
            ),
            Center(
              child: Text(
                "${(zoom * 100).toInt()}%",
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.add,
                color: AppColors.primaryStart,
              ),
              onPressed: onZoomIn,
            ),
            IconButton(
              icon: Icon(
                Icons.refresh,
                color: AppColors.primaryStart,
              ),
              onPressed: onResetZoom,
            ),
          ],
        ),
      ),
    );
  }
}