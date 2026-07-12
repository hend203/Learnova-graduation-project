import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/utils/app_router.dart';

class AIFloatingActionButton extends StatelessWidget {
  final int? lessonId;
  const AIFloatingActionButton({super.key, this.lessonId});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: true,
      elevation: 6.0,
      highlightElevation: 12.0,
      backgroundColor: Colors.transparent,
      onPressed: () => context.push(AppRouter.kChatbotView,extra: lessonId,),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryStart.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.smart_toy, color: AppColors.white, size: 26.sp),
      ),
    );
  }
}
