// lib/features/navigation/discover/views/discover_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/discover/views/book_list_screen.dart';
import 'package:learnova/features/navigation/discover/widgets/charts_section.dart';
import 'package:learnova/features/navigation/discover/widgets/discover_section_header.dart';
import 'package:learnova/features/navigation/discover/widgets/topics_list.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/search/views/search_screen.dart';
import 'package:learnova/features/navigation/home/widgets/horizontal_book_list.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';
import 'package:learnova/features/navigation/main_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _categories = [];
  List<dynamic> _charts = [];
  List<BookModel> _newReleases = [];
  List<BookModel> _topTrending = [];
  List<BookModel> _editorsPick = [];
  List<BookModel> _topFree = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiscoverData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDiscoverData() async {
    try {
      final api = ApiService();
      final data = await api.getDiscoverData();

      setState(() {
        _categories = data['categories'] as List? ?? [];
        _charts = data['charts'] as List? ?? [];
        _newReleases = (data['new_releases'] as List? ?? [])
            .map((json) => BookModel.fromJson(json))
            .toList();
        _topTrending = (data['top_trending'] as List? ?? [])
            .map((json) => BookModel.fromJson(json))
            .toList();
        _editorsPick = (data['editors_pick'] as List? ?? [])
            .map((json) => BookModel.fromJson(json))
            .toList();
        _topFree = (data['top_free'] as List? ?? [])
            .map((json) => BookModel.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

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

  void _openTopTrending() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      BookListScreen(
        title: 'Top Trending 20',
        subtitle: 'mix by Nubook',
        fetchBooks: () async {
          final result = await ApiService().getTrending20();
          return (result['books'] as List)
              .map((json) => BookModel.fromJson(json))
              .toList();
        },
        onBack: () => mainState.closeOverlay(),
      ),
    );
  }

  void _openTopFree() {
    final mainState = context.findAncestorStateOfType<MainScreenState>();
    mainState?.openOverlay(
      BookListScreen(
        title: 'Top Free 20',
        subtitle: 'mix by Nubook',
        fetchBooks: () async {
          final result = await ApiService().getTopFree20();
          return (result['books'] as List)
              .map((json) => BookModel.fromJson(json))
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

          TopicsList(categories: _categories),

          SizedBox(height: 28.h),

          ChartsSection(
            charts: _charts,
            newReleases: _newReleases,
            editorsPick: _editorsPick,
          ),

          SizedBox(height: 28.h),

          DiscoverSectionHeader(
            title: 'New Release',
            onTap: () => _openList('New Release 20', _newReleases),
          ),
          SizedBox(height: 10.h),
          HorizontalBookList(books: _newReleases),

          SizedBox(height: 28.h),

          DiscoverSectionHeader(title: 'Top Trending', onTap: _openTopTrending),
          SizedBox(height: 10.h),
          HorizontalBookList(books: _topTrending),

          SizedBox(height: 28.h),

          DiscoverSectionHeader(title: 'Top Free', onTap: _openTopFree),
          SizedBox(height: 10.h),
          HorizontalBookList(books: _topFree),

          SizedBox(height: 28.h),

          DiscoverSectionHeader(
            title: "Editor's Pick",
            onTap: () => _openList("Editor's Pick", _editorsPick),
          ),
          SizedBox(height: 10.h),
          HorizontalBookList(books: _editorsPick),

          SizedBox(height: 120.h),
        ],
      ),
    );
  }
}
