// lib/features/navigation/discover/widgets/topics_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/discover/widgets/topic_chip.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class TopicsList extends StatelessWidget {
  final List<dynamic> categories;

  const TopicsList({super.key, required this.categories});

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
      BookListScreen(
        title: topic['name'] ?? '',
        subtitle: 'Books in this category',
        fetchBooks: () async {
          final list = await ApiService().getBooksByTopic(
            topic['id'].toString(),
          );
          return list.map((json) => BookModel.fromJson(json)).toList();
        },
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final topic = categories[index];
          final gradient = _softGradients[index % _softGradients.length];

          return TopicChip(
            topic: topic,
            gradient: gradient,
            index: index, // ← أضف ده
            onTap: () => _openTopic(context, topic),
          );
        },
      ),
    );
  }
}
