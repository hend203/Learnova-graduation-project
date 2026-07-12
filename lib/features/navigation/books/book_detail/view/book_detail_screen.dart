import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/book_app_bar.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/book_header_section.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/book_stats_section.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/book_summary_section.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_detail/chapters_list.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late BookModel _book;
  bool _loadingChapters = true;

  @override
  void initState() {
    super.initState();
    _book = widget.book;

    final bloc = context.read<FavoritesBloc>();
    if (bloc.state is FavoritesLoaded) {
      _book.isFavorite = (bloc.state as FavoritesLoaded).favoriteIds.contains(
        _book.id,
      );
    }

    _fetchBookDetail();
  }

  Future<void> _fetchBookDetail() async {
    try {
      final data = await ApiService().getBookDetail(_book.id);
      if (mounted) {
        setState(() {
          _book = BookModel.fromJson(data);
          _loadingChapters = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingChapters = false);
    }
  }

  Future<void> _toggleFavorite() async {
    context.read<FavoritesBloc>().add(ToggleFavorite(_book.id));
  }

  @override
  Widget build(BuildContext context) {
    final summaryLines = _book.summary?.split('\n') ?? [];
    String shortSummary = summaryLines.take(4).join('\n');
    if (shortSummary.length > 250) {
      shortSummary = '${shortSummary.substring(0, 250)}...';
    }
    final hasMore = shortSummary.endsWith('...') || summaryLines.length > 4;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: BookAppBar(book: _book, onFavoriteTap: _toggleFavorite),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),
            BookHeaderSection(book: _book),
            SizedBox(height: 24.h),
            BookSummarySection(
              book: _book,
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
            BookStatsSection(book: _book),
            SizedBox(height: 40.h),
            Text(
              'Available Chapters',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),

            // ← هنا التغيير المهم
            _loadingChapters
                ? const Center(child: CircularProgressIndicator())
                : ChaptersList(book: _book),

            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
