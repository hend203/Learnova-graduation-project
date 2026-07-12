import 'package:learnova/features/navigation/course/play_course/models/lesson_model.dart';

class CourseModel {
  final int id;
  final String title;
  final String description;
  final String thumbnail;

  final double rating;
  final int studentsCount;

  final bool isFree;
  final bool isFeatured;

  final String? instructorName;
  final String? instructorAvatar;

  final String? categoryName;
  final int? instructorId;
  final List<LessonModel>? lessons;

  bool isFavorite;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.rating,
    required this.studentsCount,
    required this.isFree,
    required this.isFeatured,
    this.instructorName,
    this.instructorAvatar,
    this.categoryName,
    this.lessons,
    this.isFavorite = false,
    this.instructorId,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],

      title: json['title'] ?? '',

      description: json['description'] ?? '',

      thumbnail: json['thumbnail'] ?? '',

      rating: (json['rating'] ?? 0).toDouble(),

      studentsCount: json['students_count'] ?? 0,

      isFree: json['is_free'] ?? false,

      isFeatured: json['is_featured'] ?? false,

      instructorName: json['instructor_name']   // ← للـ history response
    ?? json['instructor']?['name'],        // ← للـ CourseResource العادي

      instructorAvatar: json['instructor']?['avatar'],
      instructorId: json['instructor_id'] ?? json['instructor']?['id'],

      categoryName:
          json['category_name'] // ← السطر ده
          ??
          json['category']?['name'],

      lessons: json['lessons'] != null
          ? (json['lessons'] as List)
                .map((e) => LessonModel.fromJson(e))
                .toList()
          : null,
    );
  }
}
