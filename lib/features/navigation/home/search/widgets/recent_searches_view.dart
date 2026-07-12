// lib/features/navigation/home/search/widgets/recent_searches_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/auther/view/author_info_screen.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/home/search/cubit/recent_books_cubit.dart';
import 'package:learnova/features/navigation/home/search/widgets/recent_autor_tile.dart';
import 'package:learnova/features/navigation/home/search/widgets/recent_search_chip.dart';
import 'package:learnova/features/navigation/home/search/widgets/search_result_tile.dart';

class RecentSearchesView extends StatelessWidget {
  final List<dynamic> recentSearches;
  final void Function(String label) onChipTap;
  final void Function(dynamic item) onChipDelete;
  final void Function(Map<String, dynamic> book) onBookTap;
  final void Function(String bookId) onBookLongPress;
  final VoidCallback onClearAll;

  const RecentSearchesView({
    super.key,
    required this.recentSearches,
    required this.onChipTap,
    required this.onChipDelete,
    required this.onBookTap,
    required this.onBookLongPress,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: SizedBox(
        width: double.infinity,
        child: BlocBuilder<RecentBooksCubit, List<Map<String, dynamic>>>(
          builder: (context, recentBooks) {
            final hasAnything =
                recentSearches.isNotEmpty || recentBooks.isNotEmpty;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (recentSearches.isNotEmpty) ...[
                  Text(
                    'Recent Searches',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: recentSearches.map((item) {
                      final label = item['title'] ?? item['query'] ?? '';
                      return RecentSearchChip(
                        label: label,
                        onTap: () => onChipTap(label),
                        onDelete: () => onChipDelete(item),
                      );
                    }).toList(),
                  ),
                ],

                if (recentBooks.isNotEmpty) ...[
                  SizedBox(height: 20.h),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentBooks.length,
                    itemBuilder: (context, index) {
                      final item = recentBooks[index];
                      final type = item['type'] ?? '';

                      // ── Author ───────────────────────────────
                      if (type == 'author') {
                        return RecentAuthorTile(
                          name: item['title'] ?? '',
                          image: item['cover'] ?? '',
                          role: item['author'] ?? '',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AuthorInfoScreen(
                                authorId: item['id'].toString(),
                              ),
                            ),
                          ),
                          onLongPress: () =>
                              onBookLongPress(item['id'].toString()),
                        );
                      }

                      // ── Course ───────────────────────────────
                      if (type == 'course') {
                        return SearchResultTile(
                          cover: item['cover'] ?? '',
                          title: item['title'] ?? '',
                          author: item['author'] ?? '',
                          onTap: () {
                            final course = CourseModel.fromJson({
                              'id': int.tryParse(item['id'].toString()) ?? 0,
                              'title': item['title'] ?? '',
                              'description': '',
                              'thumbnail': item['cover'] ?? '',
                              'rating': 0,
                              'students_count': 0,
                              'is_free': false,
                              'is_featured': false,
                              'instructor': {'name': item['author'] ?? ''},
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseDetailScreen(course: course),
                              ),
                            );
                          },
                          onLongPress: () =>
                              onBookLongPress(item['id'].toString()),
                        );
                      }

                      // ── Book (default) ────────────────────────
                      return SearchResultTile(
                        cover: item['cover'] ?? '',
                        title: item['title'] ?? '',
                        author: item['author'] ?? item['type'] ?? '',
                        onTap: () => onBookTap(item),
                        onLongPress: () =>
                            onBookLongPress(item['id'].toString()),
                      );
                    },
                  ),
                ],

                if (hasAnything) ...[
                  SizedBox(height: 16.h),
                  GestureDetector(
                    onTap: onClearAll,
                    child: Text(
                      'Clear recent searches',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],

                if (!hasAnything)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40.h),
                      child: Text(
                        'Type to search',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
