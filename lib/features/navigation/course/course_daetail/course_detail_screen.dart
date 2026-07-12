import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/bloc/course_favorites_bloc.dart';
import 'package:learnova/features/navigation/course/course_daetail/widgets/course_app_bar.dart';
import 'package:learnova/features/navigation/course/course_daetail/widgets/course_header_section.dart';
import 'package:learnova/features/navigation/course/course_daetail/widgets/course_stats_section.dart';
import 'package:learnova/features/navigation/course/course_daetail/widgets/course_summary_section.dart';
import 'package:learnova/features/navigation/course/course_daetail/widgets/lesson_list.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late CourseModel _course;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _course = widget.course; // مؤقتاً
    context.read<CourseFavoritesBloc>().add(LoadCourseFavorites());
    _loadFullCourse();
  }

  Future<void> _loadFullCourse() async {
    try {
      final full = await ApiService().getCourseDetail(widget.course.id);
      setState(() {
        _course = full;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleFavorite() async {
    context.read<CourseFavoritesBloc>().add(
      ToggleCourseFavorite(_course.id.toString()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summaryLines = _course.description.split('\n') ?? [];
    String shortSummary = summaryLines.take(4).join('\n');
    if (shortSummary.length > 250) {
      shortSummary = '${shortSummary.substring(0, 250)}...';
    }
    final hasMore = shortSummary.endsWith('...') || summaryLines.length > 4;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CourseAppBar(course: _course, onFavoriteTap: _toggleFavorite),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  CourseHeaderSection(course: _course),
                  SizedBox(height: 24.h),
                  CourseSummarySection(
                    course: _course,
                    shortSummary: shortSummary,
                    hasMore: hasMore,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    shortSummary,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  CourseStatsSection(course: _course),
                  SizedBox(height: 40.h),
                  Text(
                    'Available Lessons',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  LessonsList(course: _course), // ← دلوقتي فيها lessons
                  SizedBox(height: 100.h),
                ],
              ),
            ),
    );
  }
}
