import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/course/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/home/widgets/daily_recommended.dart';
import 'package:learnova/features/navigation/course/home/widgets/horizontal_course_list.dart';
import 'package:learnova/features/navigation/course/home/widgets/you_might_also_like.dart';
import 'package:learnova/features/navigation/home/search/views/search_screen.dart';
import 'package:learnova/features/navigation/main_screen.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';

class CourseHomeScreen extends StatefulWidget {
  const CourseHomeScreen({super.key});

  @override
  State<CourseHomeScreen> createState() => _CourseHomeScreenState();
}

class _CourseHomeScreenState extends State<CourseHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<CourseModel> _dailyRecommended = [];
  List<CourseModel> _continueWatching = [];
  List<CourseModel> _newReleases = [];
  List<CourseModel> _youMightLike = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final api = ApiService();
      final data = await api.getCourseHomeData();

      setState(() {
        _dailyRecommended = (data['daily_recommended'] as List? ?? [])
            .map((e) => CourseModel.fromJson(e))
            .toList();

        _continueWatching = (data['continue_watching'] as List? ?? [])
            .map((e) => CourseModel.fromJson(e))
            .toList();

        _newReleases = (data['new_releases'] as List? ?? [])
            .map((e) => CourseModel.fromJson(e))
            .toList();

        _youMightLike = (data['you_might_like'] as List? ?? [])
            .map((e) => CourseModel.fromJson(e))
            .toList();

        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openCourseList(String title, List<CourseModel> courses) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();

    mainState?.openOverlay(
      CourseListScreen(
        title: title,
        subtitle: 'mix by Learnova',
        fetchCourses: () async => courses, // ترجع القائمة مباشرة
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }
  // في _CourseHomeScreenState

  // أضيفي الدالة دي
  void _openContinueWatchingInProfile() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.goToProfileTab(1); // 1 = History tab
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),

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

          _sectionHeader(
            'Daily Recommended',
            onTap: () =>
                _openCourseList('Daily Recommended', _dailyRecommended),
          ),
          SizedBox(height: 10.h),
          DailyRecommendedCourses(daily: _dailyRecommended),

          SizedBox(height: 16.h),

          _sectionHeader(
            'Continue Watching',
            onTap: _openContinueWatchingInProfile, // ← زي الكتب
          ),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _continueWatching, title: null),

          SizedBox(height: 16.h),

          _sectionHeader(
            'New Releases',
            onTap: () => _openCourseList('New Releases', _newReleases),
          ),
          SizedBox(height: 10.h),
          HorizontalCourseList(courses: _newReleases, title: null),

          SizedBox(height: 16.h),

          _sectionHeader(
            'You Might Also Like',
            onTap: () => _openCourseList('You Might Also Like', _youMightLike),
          ),
          SizedBox(height: 10.h),
          YouMightAlsoLike(recommended: _youMightLike),

          SizedBox(height: 80.h),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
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
            onPressed: onTap,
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
