// lib/features/navigation/discover/screens/book_list_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart';
import 'package:learnova/features/navigation/discover/widgets/section_header.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookListScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  // ← الدالة اللي بتجيب البيانات، بتختلف حسب الشاشة (trending, free, topic...)
  final Future<List<BookModel>> Function() fetchBooks;
  final VoidCallback? onBack;

  const BookListScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fetchBooks,
    this.onBack,
  });

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  List<BookModel> _books = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final books = await widget.fetchBooks();
      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(body: Center(child: Text('Error: $_error')));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SectionHeader(
              title: widget.title,
              subtitle: widget.subtitle,
              backgroundImage: "assets/images/top_trending.png",
              isAsset: true,
              backgroundColor: Colors.white,
              onBack: widget.onBack ?? () => Navigator.pop(context),
            ),
          ),
          if (_books.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: Text('No books found')),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final book = _books[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: CachedNetworkImage(
                        imageUrl: book.cover,
                        width: 55.w,
                        height: 55.h,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: Colors.grey[300]),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.book),
                        ),
                      ),
                    ),
                    title: Text(
                      book.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      book.author ?? '',
                      style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                    ),
                    trailing: const Icon(Icons.more_vert),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailScreen(book: book),
                        ),
                      );
                    },
                  );
                }, childCount: _books.length),
              ),
            ),
        ],
      ),
    );
  }
}
