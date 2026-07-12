// lib/features/navigation/home/models/book_model.dart

import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/features/navigation/books/book_detail/models/chapter_model.dart';

class BookModel {
  final String id;
  final String title;
  final String? author;
  final String cover;
  final String? category;
  final int? pageAmount;
  final double? rating;
  final String? summary;
  final String? pdf;
  final String? status;
  final String? isbn;
  final List<ChapterModel>? chapters;
  bool isFavorite;
  final int authorId;

  // داخل class BookModel

  BookModel({
    required this.id,
    required this.title,
    this.author,
    required this.cover,
    this.category,
    this.pageAmount,
    this.rating,
    this.summary,
    this.pdf,
    this.status,
    this.isbn,
    this.chapters,
    this.isFavorite = false,
    required this.authorId,
  });
  void toggleFavorite() {
    isFavorite = !isFavorite;
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final base = AppConstants.baseUrl.replaceAll('/api', '');
    String coverUrl =
        'https://placehold.co/300x400/222222/FFFFFF/png?text=No+Cover';
    final rawCover = json['cover_image'] ?? json['cover'];
    if (rawCover != null && rawCover.toString().trim().isNotEmpty) {
      String cover = rawCover.toString().trim();
      coverUrl = cover.startsWith('http')
          ? cover
          : '$base${cover.startsWith('/') ? '' : '/'}$cover';
    }

    // معالجة الـ PDF
    String? pdfUrl;
    final rawPdf = json['pdf'] ?? json['file_path'];
    if (rawPdf != null && rawPdf.toString().isNotEmpty) {
      String path = rawPdf.toString().trim();
      pdfUrl = path.startsWith('http')
          ? path
          : '$base${path.startsWith('/') ? '' : '/'}$path';
    }
    // جوا BookModel.fromJson

    final List<ChapterModel>? chapters = (json['chapters'] as List<dynamic>?)
        ?.map((e) => ChapterModel.fromJson(e))
        .toList();
    return BookModel(
      authorId: json['author_id'] ?? 0,
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown Title',
      author:
          json['author_name'] ?? json['author'] as String? ?? 'Unknown Author',
      // cover: coverUrl,
      category: json['category_name'] ?? json['category'] as String?,
      pageAmount: json['page_count'] as int? ?? json['pageAmount'] as int?,
      rating:
          (json['average_rating'] as num?)?.toDouble() ??
          (json['rating'] as num?)?.toDouble(),
      summary: json['description'] ?? json['summary'] as String?,
      // pdf: pdfUrl, // ← هنا التصليح المهم
      // No need to build the URL manually anymore
      pdf: pdfUrl,
      cover:
          json['cover_image'] as String? ??
          'https://placehold.co/300x400/222222/FFFFFF/png?text=No+Cover',
      isbn: json['isbn'] as String?,
      status: json['status'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      chapters: (json['chapters'] as List<dynamic>?)
          ?.map((e) => ChapterModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
