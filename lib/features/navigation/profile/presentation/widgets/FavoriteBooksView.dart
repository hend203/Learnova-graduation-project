import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class FavoriteBooksView extends StatefulWidget {
  const FavoriteBooksView({super.key});

  @override
  State<FavoriteBooksView> createState() => _FavoriteBooksViewState();
}

class _FavoriteBooksViewState extends State<FavoriteBooksView> {
  List<BookModel> books = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final data = await ApiService().getFavoriteBooks();
      setState(() {
        books = data.map((e) => BookModel.fromJson(e)).toList();
        loading = false;
      });
    } catch (e) {
      print('Error loading favorites: $e');
      setState(() => loading = false);
    }
  }

  Future<void> _removeFromFavorites(String bookId) async {
    try {
      await ApiService().toggleBookFavorite(bookId);
      setState(() {
        books.removeWhere((book) => book.id == bookId);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove from favorites')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (books.isEmpty) {
      return const Center(
        child: Text('No favorites yet', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];

        return Dismissible(
          key: Key(book.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: AppColors.primaryStart,
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 20.w),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Remove Favorite'),
                content: Text('Remove "${book.title}" from favorites?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => _removeFromFavorites(book.id),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: book.cover,
                width: 55.w,
                height: 55.h,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: AppColors.greyBackground),
                errorWidget: (context, url, error) =>
                    Icon(Icons.book, color: AppColors.grey),
              ),
            ),
            title: Text(book.title),
            subtitle: Text(book.author ?? ''),
            trailing: const Icon(Icons.more_vert),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookDetailScreen(book: book),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
