// lib/features/navigation/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/search/views/search_screen.dart';
import 'package:learnova/features/navigation/home/widgets/daily_recommended.dart';
import 'package:learnova/features/navigation/home/widgets/horizontal_book_list.dart';
import 'package:learnova/features/navigation/home/widgets/you_might_also_like.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onTabSelected;

  const HomeScreen({super.key, this.onTabSelected});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<BookModel> _dailyRecommended = [];
  List<BookModel> _recentlyPlayed = [];
  List<BookModel> _newReleases = [];
  List<BookModel> _youMightLike = [];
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
      final homeData = await api.getHomeData();

      setState(() {
        _dailyRecommended = (homeData['daily_recommended'] as List? ?? [])
            .map((e) => BookModel.fromJson(e))
            .toList();

        _recentlyPlayed = (homeData['recently_played'] as List? ?? [])
            .map((e) => BookModel.fromJson(e))
            .toList();

        _newReleases = (homeData['new_releases'] as List? ?? [])
            .map((e) => BookModel.fromJson(e))
            .toList();

        _youMightLike = (homeData['you_might_like'] as List? ?? [])
            .map((e) => BookModel.fromJson(e))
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

  // ← Recently Played بس هي اللي تنقل لـ History tab في البروفايل
  void _openRecentlyPlayedInProfile() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.goToProfileTab(1); // 1 = History tab
  }

  // ← الباقي (Daily Recommended, New Release, You Might Also Like) بتفتح BookListScreen عادي
  void _openList(String title, List<BookModel> books) {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      BookListScreen(
        title: title,
        subtitle: 'mix by Nubook',
        fetchBooks: () async => books,
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(body: Center(child: Text('Error: $_error')));
    }

    final daily = _dailyRecommended;
    final recently = _recentlyPlayed;
    final newRelease = _newReleases;
    final recommended = _youMightLike;

    return Scaffold(
      // floatingActionButton: const AIFloatingActionButton(),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SearchScreen(),
                    ),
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
                onTap: () => _openList('Daily Recommended', daily),
              ),
              SizedBox(height: 10.h),
              DailyRecommended(daily: daily),

              SizedBox(height: 16.h),

              _sectionHeader(
                'Recently Played',
                onTap:
                    _openRecentlyPlayedInProfile, // ← دي بس اللي تروح للبروفايل
              ),
              SizedBox(height: 10.h),
              recently.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: const Text('No books played yet'),
                    )
                  : HorizontalBookList(books: recently),

              SizedBox(height: 16.h),

              _sectionHeader(
                'New Release',
                onTap: () => _openList('New Release', newRelease),
              ),
              SizedBox(height: 10.h),
              HorizontalBookList(books: newRelease),

              SizedBox(height: 16.h),

              _sectionHeader(
                'You Might Also Like',
                onTap: () => _openList('You Might Also Like', recommended),
              ),
              SizedBox(height: 10.h),
              YouMightAlsoLike(recommended: recommended),

              SizedBox(height: 80.h),
            ],
          ),
        ),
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
