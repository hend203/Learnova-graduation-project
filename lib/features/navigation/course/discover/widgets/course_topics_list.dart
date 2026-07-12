// lib/features/navigation/course/discover/widgets/course_topics_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/course/discover/widgets/course_topic_chip.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class CourseTopicsList extends StatelessWidget {
  final List<dynamic> categories;

  const CourseTopicsList({super.key, required this.categories});

  static const List<Gradient> _softGradients = [
    AppColors.conteaner1,
    AppColors.conteaner2,
    AppColors.conteaner3,
    AppColors.conteaner4,
    AppColors.conteaner5,
    AppColors.conteaner6,
    AppColors.conteaner7,
    AppColors.conteaner8,
    AppColors.conteaner9,
    AppColors.conteaner10,
  ];

  void _openTopic(BuildContext context, dynamic topic) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      CourseListScreen(
        title: topic['name'] ?? 'Category',
        subtitle: 'Courses in this category',
        fetchCourses: () async {
          final list = await ApiService().getCoursesByCategory(
            topic['id'].toString(),
          );
          return list.map((json) => CourseModel.fromJson(json)).toList();
        },
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 125.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final topic = categories[index];
          final gradient = _softGradients[index % _softGradients.length];

          return CourseTopicChip(
            topic: topic,
            gradient: gradient,
            index: index,
            onTap: () => _openTopic(context, topic),
          );
        },
      ),
    );
  }
}
