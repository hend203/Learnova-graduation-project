// lib/features/navigation/books/book_detail/models/chapter_model.dart

class ChapterModel {
  final int id;
  final String title;
  final int? chapterNumber;
  final int? durationSeconds;

  ChapterModel({
    required this.id,
    required this.title,
    this.chapterNumber,
    this.durationSeconds,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      id: json['id'],
      title: json['title'] ?? '',
      chapterNumber: json['chapter_number'],
      durationSeconds: json['duration_seconds'],
    );
  }
}