// lib/features/navigation/home/search/widgets/search_tabs.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';

class SearchTabs extends StatelessWidget {
  final TabController controller;
  final ValueChanged<int> onTap;

  const SearchTabs({super.key, required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      isScrollable: true,
      labelColor: AppColors.primaryStart,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primaryStart,
      labelStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
      onTap: onTap,
      tabs: const [
        Tab(text: 'Search All'),
        Tab(text: 'By Narrator/Penulis'),
        Tab(text: 'By Buku'),
        Tab(text: 'By Course'),
        Tab(text: 'By Instructor'),
      ],
    );
  }
}
