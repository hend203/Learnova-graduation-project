// lib/features/navigation/course/course_info/view/course_info_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/course_info/models/similar_instructor_model.dart';
import 'package:learnova/features/navigation/course/course_info/widgets/rating_course.dart';
import 'package:learnova/features/navigation/course/course_info/widgets/similar_instructor.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/home/widgets/horizontal_course_list.dart';
import 'package:learnova/features/navigation/course/instractor/view/instructor_info_screen.dart';

class CourseInfoScreen extends StatefulWidget {
  final CourseModel course;

  const CourseInfoScreen({super.key, required this.course});

  @override
  State<CourseInfoScreen> createState() => _CourseInfoScreenState();
}

class _CourseInfoScreenState extends State<CourseInfoScreen> {
  List<CourseModel> _allCourses = [];
  List<SimilarInstructorModel> _similarInstructors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _loadSimilarInstructors(); // ← فتحناه
  }

  Future<void> _loadCourses() async {
    try {
      final api = ApiService();
      final data = await api.getAllCourses();

      setState(() {
        _allCourses = data.map((json) => CourseModel.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading courses: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadSimilarInstructors() async {
    try {
      final data = await ApiService()
          .getInstructors(); // ← instructors مش authors
      final all = data
          .map((e) => SimilarInstructorModel.fromJson(e))
          .where((i) => i.id != widget.course.instructorId)
          .toList();
      all.shuffle();
      setState(() => _similarInstructors = all.take(6).toList());
    } catch (e) {
      debugPrint('Error loading similar instructors: $e');
    }
  }

  void _onInstructorTap(SimilarInstructorModel instructor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InstructorInfoScreen(
          instructorId: instructor.id.toString(), // ← الحل
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // كورسات مشابهة (نفس الـ category)
    final similarCourses = _allCourses.where((c) {
      final cCat = c.categoryName?.toLowerCase().trim();
      final wCat = widget.course.categoryName?.toLowerCase().trim();

      return cCat != null &&
          wCat != null &&
          c.id != widget.course.id &&
          cCat == wCat;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Summary',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            Text(
              'Course Summary',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              widget.course.description ?? 'No description available.',
              style: TextStyle(
                fontSize: 15.sp,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),

            SizedBox(height: 40.h),

            Text(
              'Ratings and reviews',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.star_rounded, color: Colors.amber, size: 28.sp),
                SizedBox(width: 8.w),
                Text(
                  widget.course.rating.toStringAsFixed(1) ?? '4.2',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              '${widget.course.studentsCount ?? 0} students',
              style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
            ),

            SizedBox(height: 16.h),
            CourseRatingSection(widget: widget),
            SizedBox(height: 8.h),
            Text('Rate this course', style: TextStyle(fontSize: 16.sp)),
            SizedBox(height: 8.h),
            Text(
              'Write a review',
              style: TextStyle(
                color: AppColors.primaryStart,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 40.h),

            _sectionHeader('Similar Courses'),
            SizedBox(height: 10.h),
            HorizontalCourseList(courses: similarCourses),

            SizedBox(height: 40.h),

            _sectionHeader('Similar Instructors'),
            SizedBox(height: 12.h),
            SimilarInstructor(
              similarInstructors: _similarInstructors,
              onInstructorTap: _onInstructorTap,
            ),

            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'See All',
              style: TextStyle(color: AppColors.primaryStart, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}
