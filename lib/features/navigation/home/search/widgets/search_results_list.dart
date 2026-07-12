// lib/features/navigation/home/search/widgets/search_results_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/auther/view/author_info_screen.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/search/cubit/recent_books_cubit.dart';
import 'package:learnova/features/navigation/home/search/widgets/author_result_tile.dart';
import 'package:learnova/features/navigation/home/search/widgets/course_result_tile.dart';
import 'package:learnova/features/navigation/home/search/widgets/instructor_result_tile.dart';
import 'package:learnova/features/navigation/home/search/widgets/search_result_tile.dart';

const int _kTabAll = 0;

class SearchResultsList extends StatelessWidget {
  final bool isSearching;
  final String query;
  final List<BookModel> bookResults;
  final List<dynamic> authorResults;
  final List<dynamic> courseResults;
  final List<dynamic> instructorResults;
  final void Function(BookModel book) onBookTap;
  final int currentTab;

  const SearchResultsList({
    super.key,
    required this.isSearching,
    required this.query,
    required this.bookResults,
    required this.authorResults,
    required this.courseResults,
    required this.instructorResults,
    required this.onBookTap,
    required this.currentTab,
  });

  void _onCourseTap(BuildContext context, dynamic json) {
    final map = json as Map<String, dynamic>;
    final course = CourseModel.fromJson(map);

    // حفظ في الـ history زي الكتب بالظبط
    context.read<RecentBooksCubit>().addBook({
      'id': course.id.toString(),
      'title': course.title,
      'author': course.instructorName ?? '',
      'type': 'course',
      'cover': course.thumbnail,
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isSearching) return const Center(child: CircularProgressIndicator());

    final bool isEmpty =
        bookResults.isEmpty &&
        authorResults.isEmpty &&
        courseResults.isEmpty &&
        instructorResults.isEmpty;

    if (isEmpty) {
      return Center(
        child: Text(
          'No results for "$query"',
          style: TextStyle(fontSize: 18.sp, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        // ── Authors / Narrators ─────────────────────────────────
        if (authorResults.isNotEmpty) ...[
          if (currentTab == _kTabAll)
            _SectionHeader(label: 'Authors & Narrators'),
          ...authorResults.map(
            (a) => AuthorResultTile(
              name: a['name'] ?? '',
              image: a['image'] ?? '',
              role: a['role'] ?? '',
              onTap: () {
                context.read<RecentBooksCubit>().addBook({
                  'id': a['id'].toString(),
                  'title': a['name'] ?? '',
                  'author': a['role'] ?? '',
                  'cover': a['image'] ?? '',
                  'type': 'author',
                });
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AuthorInfoScreen(authorId: a['id'].toString()),
                  ),
                );
              },
            ),
          ),
        ],

        // ── Books ───────────────────────────────────────────────
        if (bookResults.isNotEmpty) ...[
          if (currentTab == 0 && authorResults.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
              child: Text(
                'Books',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ...bookResults.map(
            (book) => SearchResultTile(
              cover: book.cover,
              title: book.title,
              author: book.author,
              onTap: () => onBookTap(book),
            ),
          ),
        ],

        // ── Courses ─────────────────────────────────────────────
        if (courseResults.isNotEmpty) ...[
          if (currentTab == _kTabAll)
            _SectionHeader(
              label: 'Courses',
              topPadding: (bookResults.isNotEmpty || authorResults.isNotEmpty)
                  ? 16.0
                  : 0.0,
            ),
          ...courseResults.map(
            (course) => CourseResultTile(
              thumbnail: course['thumbnail'] ?? '',
              title: course['title'] ?? '',
              instructorName: course['instructor']?['name'],
              categoryName:
                  course['category_name'] ?? course['category']?['name'],
              rating: (course['rating'] as num?)?.toDouble(),
              // isFree: course['is_free'] ?? false,
              onTap: () => _onCourseTap(context, course),
            ),
          ),
        ],

        // ── Instructors ─────────────────────────────────────────
        if (instructorResults.isNotEmpty) ...[
          if (currentTab == _kTabAll)
            _SectionHeader(
              label: 'Instructors',
              topPadding: courseResults.isNotEmpty ? 16.0 : 0.0,
            ),
          ...instructorResults.map(
            (instructor) => InstructorResultTile(
              name: instructor['name'] ?? '',
              image: instructor['avatar'] ?? instructor['image'] ?? '',
              title: instructor['title'] ?? instructor['bio'],
              onTap: () {
                // TODO: Navigator.push to InstructorProfileScreen
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final double topPadding;

  const _SectionHeader({required this.label, this.topPadding = 0.0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: 8.h),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
