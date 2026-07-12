import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:learnova/features/navigation/books/domain/entities/book_entity.dart';
 
class BooksHorizontalSection extends StatelessWidget {
  final String title;
  final List<BookEntity> books;
  final VoidCallback? onSeeAll;
 
  const BooksHorizontalSection({
    super.key,
    required this.title,
    required this.books,
    this.onSeeAll,
  });
 
  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox();
 
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Header ──────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
 
        // ─── Horizontal Book List ─────────────────
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                _HorizontalBookCard(book: books[index]),
          ),
        ),
      ],
    );
  }
}
 
class _HorizontalBookCard extends StatelessWidget {
  final BookEntity book;
 
  const _HorizontalBookCard({required this.book});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to book detail
      },
      child: SizedBox(
        width: 110,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Cover ───────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.coverImage != null
                  ? CachedNetworkImage(
                      imageUrl: book.coverImage!,
                      width: 110,
                      height: 145,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _placeholder(),
                      errorWidget: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(height: 8),
 
            // ─── Title ───────────────────────────
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
 
            // ─── Author ──────────────────────────
            if (book.authorName != null)
              Text(
                book.authorName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
          ],
        ),
      ),
    );
  }
 
  Widget _placeholder() => Container(
        width: 110,
        height: 145,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.book, color: Colors.white24, size: 36),
      );
}
 