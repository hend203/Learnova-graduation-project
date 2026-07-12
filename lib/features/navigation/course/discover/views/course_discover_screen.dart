// lib/features/navigation/course/discover/views/course_discover_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/course/discover/widgets/charts_section.dart';
import 'package:learnova/features/navigation/course/discover/widgets/course_section_header.dart';
import 'package:learnova/features/navigation/course/discover/widgets/course_topics_list.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/home/widgets/horizontal_course_list.dart';
import 'package:learnova/features/navigation/home/search/views/search_screen.dart';
import 'package:learnova/features/navigation/main_screen.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';

class CourseDiscoverScreen extends StatefulWidget {
  const CourseDiscoverScreen({super.key});

  @override
  State<CourseDiscoverScreen> createState() => _CourseDiscoverScreenState();
}

class _CourseDiscoverScreenState extends State<CourseDiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _categories = [];
  List<dynamic> _charts = [];
  List<CourseModel> _newReleases = [];
  List<CourseModel> _topTrending = [];
  List<CourseModel> _featured = [];
  List<CourseModel> _topFree = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourseDiscoverData();
  }

  Future<void> _loadCourseDiscoverData() async {
    try {
      final api = ApiService();
      final data = await api.getCourseDiscoverData();

      setState(() {
        // ✅ نحافظ على كل البيانات + نرتب حسب الـ ID (مهم جداً)
        List<dynamic> categoriesList = (data['categories'] as List? ?? []);

        // ترتيب حسب الـ id تصاعدياً (Programming = 1 يكون الأول)
        categoriesList.sort((a, b) {
          int idA = int.tryParse(a['id'].toString()) ?? 0;
          int idB = int.tryParse(b['id'].toString()) ?? 0;
          return idA.compareTo(idB);
        });

        _categories = categoriesList;

        _charts = data['charts'] as List? ?? [];

        _newReleases = (data['new_releases'] as List? ?? [])
            .map((json) => CourseModel.fromJson(json))
            .toList();

        _topTrending = (data['top_trending'] as List? ?? [])
            .map((json) => CourseModel.fromJson(json))
            .toList();

        _featured = (data['featured'] as List? ?? [])
            .map((json) => CourseModel.fromJson(json))
            .toList();

        _topFree = (data['top_free'] as List? ?? [])
            .map((json) => CourseModel.fromJson(json))
            .toList();

        _isLoading = false;
      });
    } catch (e) {
      print('Error loading course discover: $e');
      setState(() => _isLoading = false);
    }
  }

  void _openList(String title, List<CourseModel> courses) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      CourseListScreen(
        title: title,
        subtitle: 'mix by Nubook',
        fetchCourses: () async => courses,
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  void _openTopTrending() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      CourseListScreen(
        title: 'Top Trending Courses',
        subtitle: 'mix by Nubook',
        fetchCourses: () async {
          final result = await ApiService().getCourseTrending20();
          return (result['courses'] as List? ?? [])
              .map((json) => CourseModel.fromJson(json))
              .toList();
        },
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  void _openTopFree() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      CourseListScreen(
        title: 'Top Free Courses',
        subtitle: 'mix by Nubook',
        fetchCourses: () async {
          final result = await ApiService().getCourseTopFree20();
          return (result['courses'] as List? ?? [])
              .map((json) => CourseModel.fromJson(json))
              .toList();
        },
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 40.h),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            child: AbsorbPointer(
              absorbing: true,
              child: CustomSearchBar(searchController: _searchController),
            ),
          ),
          SizedBox(height: 20.h),

          CourseTopicsList(categories: _categories),

          SizedBox(height: 28.h),

          if (_charts.isNotEmpty)
            CourseChartsSection(
              charts: _charts,
              newReleases: _newReleases,
              featured: _featured,
            ),

          SizedBox(height: 28.h),
          CourseSectionHeader(
            title: 'New Releases',
            onTap: () => _openList('New Releases', _newReleases),
          ),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _newReleases),

          SizedBox(height: 28.h),
          CourseSectionHeader(title: 'Top Trending', onTap: _openTopTrending),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _topTrending),

          SizedBox(height: 28.h),
          CourseSectionHeader(title: 'Top Free', onTap: _openTopFree),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _topFree),

          SizedBox(height: 28.h),
          CourseSectionHeader(
            title: "Featured",
            onTap: () => _openList("Featured Courses", _featured),
          ),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _featured),

          SizedBox(height: 120.h),
        ],
      ),
    );
  }
}
