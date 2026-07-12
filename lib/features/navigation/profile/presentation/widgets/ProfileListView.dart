import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart'; // ← أضف الـ import ده
import 'package:learnova/features/navigation/home/models/book_model.dart';

class ProfileListView extends StatefulWidget {
  final Future<List<BookModel>> Function() loadData;
  final Future<void> Function(String bookId)? onDelete;
  final String emptyMessage;

  const ProfileListView({
    super.key,
    required this.loadData,
    this.onDelete,
    this.emptyMessage = "No items yet",
  });

  @override
  State<ProfileListView> createState() => _ProfileListViewState();
}

class _ProfileListViewState extends State<ProfileListView> {
  List<BookModel> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.loadData();
      setState(() {
        items = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _deleteItem(String bookId) async {
    if (widget.onDelete == null) return;

    try {
      await widget.onDelete!(bookId);
      setState(() {
        items.removeWhere((book) => book.id == bookId);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to remove item')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          widget.emptyMessage,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final book = items[index];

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
                title: const Text('Remove Item'),
                content: Text('Remove "${book.title}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: AppColors.primaryStart),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => _deleteItem(book.id),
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
