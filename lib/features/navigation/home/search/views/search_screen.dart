// lib/features/navigation/home/search/view/search_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/search/cubit/recent_books_cubit.dart';
import 'package:learnova/features/navigation/home/search/widgets/recent_searches_view.dart';
import 'package:learnova/features/navigation/home/search/widgets/search_app_bar.dart';
import 'package:learnova/features/navigation/home/search/widgets/search_results_list.dart';
import 'package:learnova/features/navigation/home/search/widgets/search_tabs.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';

// Tab indices
const int kTabAll = 0;
const int kTabAuthors = 1;
const int kTabBooks = 2;
const int kTabCourses = 3;
const int kTabInstructors = 4;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final ApiService _api = ApiService();

  String _searchQuery = '';
  List<BookModel> _bookResults = [];
  List<dynamic> _authorResults = [];
  List<dynamic> _courseResults = [];
  List<dynamic> _instructorResults = [];
  List<dynamic> _recentSearches = [];
  bool _isSearching = false;
  bool _isLoadingHistory = true;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadRecentSearches();
    _searchController.addListener(() {
      if (_searchController.text.trim().isEmpty && _hasSearched) {
        setState(() {
          _hasSearched = false;
          _bookResults = [];
          _authorResults = [];
          _courseResults = [];
          _instructorResults = [];
          _searchQuery = '';
        });
      }
    });
  }

  Future<void> _loadRecentSearches() async {
    setState(() => _isLoadingHistory = true);
    try {
      final data = await _api.getInitialSearchData();
      setState(() {
        _recentSearches = (data['recent_searches'] as List<dynamic>?) ?? [];
        _isLoadingHistory = false;
      });
    } catch (e) {
      setState(() {
        _recentSearches = [];
        _isLoadingHistory = false;
      });
    }
  }

  Future<void> _onSearchSubmit() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _searchQuery = query;
      _hasSearched = true;
    });

    await _performSearch(query);

    if (_tabController.index == kTabAll) {
      _loadRecentSearches();
    }
  }

  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);
    try {
      final currentTab = _tabController.index;

      switch (currentTab) {
        case kTabAll:
          // Search books + authors + courses + instructors
          final results = await Future.wait([
            _api.aiSemanticSearch(query),
            _api.getAuthors(),
            _api.searchCourses(query),
            _api.searchInstructors(query),
          ]);
          final rawBooks = results[0];
          final rawAuthors = results[1];
          final rawCourses = results[2];
          final rawInstructors = results[3];

          setState(() {
            _bookResults = rawBooks.map((j) => BookModel.fromJson(j)).toList();
            _authorResults = rawAuthors
                .where(
                  (a) => a['name'].toString().toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .take(3)
                .toList();
            _courseResults = rawCourses.take(3).toList();
            _instructorResults = rawInstructors
                .where(
                  (i) => i['name'].toString().toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .take(3)
                .toList();
            _isSearching = false;
          });
          break;

        case kTabAuthors:
          final rawAuthors = await _api.getAuthors();
          setState(() {
            _authorResults = rawAuthors
                .where(
                  (a) => a['name'].toString().toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .toList();
            _bookResults = [];
            _courseResults = [];
            _instructorResults = [];
            _isSearching = false;
          });
          break;

        case kTabBooks:
          final rawBooks = await _api.searchByType('books', query);
          setState(() {
            _bookResults = rawBooks.map((j) => BookModel.fromJson(j)).toList();
            _authorResults = [];
            _courseResults = [];
            _instructorResults = [];
            _isSearching = false;
          });
          break;

        case kTabCourses:
          final rawCourses = await _api.searchCourses(query);
          setState(() {
            _courseResults = rawCourses;
            _bookResults = [];
            _authorResults = [];
            _instructorResults = [];
            _isSearching = false;
          });
          break;

        case kTabInstructors:
          final rawInstructors = await _api.searchInstructors(query);
          setState(() {
            _instructorResults = rawInstructors
                .where(
                  (i) => i['name'].toString().toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .toList();
            _bookResults = [];
            _authorResults = [];
            _courseResults = [];
            _isSearching = false;
          });
          break;
      }
    } catch (e) {
      setState(() {
        _bookResults = [];
        _authorResults = [];
        _courseResults = [];
        _instructorResults = [];
        _isSearching = false;
      });
    }
  }

  Future<void> _deleteHistoryItem(dynamic item) async {
    final id = item['id'].toString();
    final oldList = List.from(_recentSearches);
    setState(
      () => _recentSearches.removeWhere((e) => e['id'].toString() == id),
    );
    try {
      await _api.clearSearchHistory(id: id);
    } catch (e) {
      setState(() => _recentSearches = oldList);
    }
  }

  Future<void> _clearAllHistory() async {
    final old = List.from(_recentSearches);
    setState(() => _recentSearches = []);
    try {
      await _api.clearSearchHistory();
    } catch (e) {
      setState(() => _recentSearches = old);
    }
  }

  void _onBookTap(BookModel book) {
    context.read<RecentBooksCubit>().addBook({
      'id': book.id,
      'title': book.title,
      'author': book.author,
      'type': book.category ?? book.author ?? 'Buku',
      'cover': book.cover,
    });
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
    );
  }

  void _onRecentBookTap(Map<String, dynamic> book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailScreen(book: BookModel.fromJson(book)),
      ),
    );
  }

  void _onChipTap(String label) {
    _searchController.text = label;
    _onSearchSubmit();
  }

  void _onClearAll() {
    _clearAllHistory();
    context.read<RecentBooksCubit>().clear();
  }

  void _onBack() {
    if (_hasSearched) {
      setState(() {
        _hasSearched = false;
        _bookResults = [];
        _authorResults = [];
        _courseResults = [];
        _instructorResults = [];
        _searchQuery = '';
        _searchController.clear();
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            SearchAppBar(onBack: _onBack),
            CustomSearchBar(
              searchController: _searchController,
              onSearch: _onSearchSubmit,
            ),
            SearchTabs(
              controller: _tabController,
              onTap: (_) {
                if (_hasSearched && _searchQuery.isNotEmpty) {
                  _performSearch(_searchQuery);
                }
              },
            ),
            Expanded(
              child: _isLoadingHistory
                  ? const Center(child: CircularProgressIndicator())
                  : !_hasSearched
                  ? RecentSearchesView(
                      recentSearches: _recentSearches,
                      onChipTap: _onChipTap,
                      onChipDelete: _deleteHistoryItem,
                      onBookTap: _onRecentBookTap,
                      onBookLongPress: (id) =>
                          context.read<RecentBooksCubit>().removeBook(id),
                      onClearAll: _onClearAll,
                    )
                  : SearchResultsList(
                      isSearching: _isSearching,
                      query: _searchQuery,
                      bookResults: _bookResults,
                      authorResults: _authorResults,
                      courseResults: _courseResults,
                      instructorResults: _instructorResults,
                      onBookTap: _onBookTap,
                      currentTab: _tabController.index,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
