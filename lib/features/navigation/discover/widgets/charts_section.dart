// lib/features/navigation/discover/widgets/charts_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/discover/widgets/chart_card.dart';
import 'package:learnova/features/navigation/discover/widgets/discover_section_header.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class ChartsSection extends StatelessWidget {
  final List<dynamic> charts;
  final List<BookModel> newReleases;
  final List<BookModel> editorsPick;

  const ChartsSection({
    super.key,
    required this.charts,
    required this.newReleases,
    required this.editorsPick,
  });

  void _openChart(BuildContext context, String chartId, String title) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();

    Future<List<BookModel>> Function() fetcher;
    switch (chartId) {
      case 'trending':
        fetcher = () async {
          final result = await ApiService().getTrending20();
          return (result['books'] as List)
              .map((json) => BookModel.fromJson(json))
              .toList();
        };
        break;
      case 'free':
        fetcher = () async {
          final result = await ApiService().getTopFree20();
          return (result['books'] as List)
              .map((json) => BookModel.fromJson(json))
              .toList();
        };
        break;
      case 'new_release':
        fetcher = () async => newReleases;
        break;
      default:
        fetcher = () async => editorsPick;
    }

    mainState?.openOverlay(
      BookListScreen(
        title: title,
        subtitle: 'mix by Nubook',
        fetchBooks: fetcher,
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DiscoverSectionHeader(title: 'Charts'),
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

              return ChartCard(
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
