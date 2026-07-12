// lib/features/navigation/course/discover/widgets/course_charts_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/course/discover/widgets/course_chart_card.dart';
import 'package:learnova/features/navigation/course/discover/widgets/course_section_header.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class CourseChartsSection extends StatelessWidget {
  final List<dynamic> charts;
  final List<CourseModel> newReleases;
  final List<CourseModel> featured;

  const CourseChartsSection({
    super.key,
    required this.charts,
    required this.newReleases,
    required this.featured,
  });

  void _openChart(BuildContext context, String chartId, String title) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();

    Future<List<CourseModel>> Function() fetcher;

    switch (chartId) {
      case 'trending':
        fetcher = () async {
          final result = await ApiService().getCourseTrending20();
          return (result['courses'] as List? ?? [])
              .map((json) => CourseModel.fromJson(json))
              .toList();
        };
        break;
      case 'free':
        fetcher = () async {
          final result = await ApiService().getCourseTopFree20();
          return (result['courses'] as List? ?? [])
              .map((json) => CourseModel.fromJson(json))
              .toList();
        };
        break;
      case 'new_release':
        fetcher = () async => newReleases;
        break;
      default:
        fetcher = () async => featured;
    }

    mainState?.openOverlay(
      CourseListScreen(
        title: title,
        subtitle: 'mix by Nubook',
        fetchCourses: fetcher,
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CourseSectionHeader(title: 'Charts'),
        SizedBox(height: 12.h),
        SizedBox(
          height: 130.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: charts.length,
            itemBuilder: (context, index) {
              final chart = charts[index] as Map<String, dynamic>;
              final title = chart['title'] as String;
              final image = chart['image'] as String;
              final chartId = chart['id'] as String;

              return CourseChartCard(
                title: title,
                image: image,
                onTap: () => _openChart(context, chartId, title),
              );
            },
          ),
        ),
      ],
    );
  }
}
