import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class CustomTabBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Home Tab (نشط في الصورة)
          _buildTabItem(
            index: 0,
            icon: Icons.home_filled,
            label: 'Home',
            isActive: currentIndex == 0,
          ),

          // Books
          _buildTabItem(
            index: 1,
            icon: Icons.menu_book_rounded,
            label: '',
            isActive: currentIndex == 1,
          ),

          // Library / Open Book
          _buildTabItem(
            index: 2,
            icon: Icons.auto_stories_rounded,
            label: '',
            isActive: currentIndex == 2,
          ),

          // Videos / Playlists
          _buildTabItem(
            index: 3,
            icon: Icons.play_circle_outline_rounded,
            label: '',
            isActive: currentIndex == 3,
          ),

          // Profile
          _buildTabItem(
            index: 4,
            icon: Icons.person_rounded,
            label: '',
            isActive: currentIndex == 4,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50.w,
            height: 50.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isActive ? AppColors.primaryGradient : null,
              color: isActive ? null : Colors.transparent,
            ),
            child: Icon(
              icon,
              size: 26.sp,
              color: isActive ? Colors.white : Colors.grey[600],
            ),
          ),
          if (label.isNotEmpty) SizedBox(height: 4.h),
          if (label.isNotEmpty)
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: isActive ? AppColors.primaryStart : Colors.grey[600],
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
        ],
      ),
    );
  }
}
