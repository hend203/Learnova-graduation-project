import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class ReaderSlider extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  final ValueChanged<double> onChanged;

  const ReaderSlider({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Slider(
        value: currentPage.toDouble(),
        min: 1,
        max: totalPages > 0 ? totalPages.toDouble() : 1,
        divisions: totalPages > 0 ? totalPages : 1,
        onChanged: onChanged,
      ),
    );
  }
}
