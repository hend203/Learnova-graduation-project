import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/auther/view/author_info_screen.dart';
import 'package:learnova/features/navigation/books/book_detail/models/similar_artist_model%20.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_info/rating_book.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_info/similar_artist.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/widgets/horizontal_book_list.dart';

class BookInfoScreen extends StatefulWidget {
  final BookModel book;

  const BookInfoScreen({super.key, required this.book});

  @override
  State<BookInfoScreen> createState() => _BookInfoScreenState();
}

class _BookInfoScreenState extends State<BookInfoScreen> {
  List<BookModel> _allBooks = [];
  List<SimilarArtistModel> _similarArtists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _loadSimilarArtists();
  }

  Future<void> _loadBooks() async {
    try {
      final api = ApiService();
      final data = await api.getAllBooks();
      setState(() {
        _allBooks = data.map((json) => BookModel.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSimilarArtists() async {
    try {
      final data = await ApiService().getAuthors();
      final all = data
          .map((e) => SimilarArtistModel.fromJson(e))
          .where((a) => a.id != widget.book.authorId)
          .toList();

      all.shuffle(); 

      setState(() {
        _similarArtists = all.take(6).toList();
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _onArtistTap(String authorName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthorInfoScreen(authorId: authorName), // الآن String
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // كتب مشابهة (نفس الـ category)
    final similarBooks = _allBooks.where((b) {
      final bCat = b.category?.toLowerCase().trim();
      final wCat = widget.book.category?.toLowerCase().trim();

      return bCat != null &&
          wCat != null &&
          b.id != widget.book.id &&
          bCat == wCat;
    }).toList();

    // مؤلفين مشابهين (كل الـ authors اللي ليهم كتب في نفس الـ category)
    final similarAuthors = _allBooks
        .where((b) => b.category == widget.book.category)
        .map((b) => b.author ?? 'Unknown')
        .toSet()
        .toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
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

            // 1. Book Summary كامل
            Text(
              'Book Summary',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              widget.book.summary ?? 'No summary available.',
              style: TextStyle(
                fontSize: 15.sp,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),

            SizedBox(height: 40.h),

            // 2. Ratings and reviews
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
                  widget.book.rating?.toStringAsFixed(1) ?? '4.2',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              '308 reviews',
              style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
            ),

            SizedBox(height: 16.h),
            // Rate this book
            SizedBox(height: 16.h),
            RatingBook(widget: widget),
            SizedBox(height: 8.h),
            Text('Rate this book', style: TextStyle(fontSize: 16.sp)),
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

            // 4. Similar Book
            _sectionHeader('Similar Book'),
            SizedBox(height: 10.h),
            HorizontalBookList(books: similarBooks),
            SizedBox(height: 40.h),

            // 5. Similar Artist CircleAvatar
            _sectionHeader('Similar Artist'),
            SizedBox(height: 12.h),
            SimilarArtist(
              similarAuthors: _similarArtists,
              onArtistTap: (artist) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AuthorInfoScreen(authorId: artist.id.toString()),
                  ),
                );
              },
            ),

            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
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
