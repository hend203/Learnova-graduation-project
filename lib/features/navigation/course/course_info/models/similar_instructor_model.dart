// lib/features/navigation/course/models/similar_instructor_model.dart

class SimilarInstructorModel {
  final int id;
  final String name;
  final String image;
  final String role; // مثلاً: "Instructor", "Expert", etc.

  SimilarInstructorModel({
    required this.id,
    required this.name,
    required this.image,
    required this.role,
  });

  factory SimilarInstructorModel.fromJson(Map<String, dynamic> json) {
    return SimilarInstructorModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      role: json['role'] ?? 'Instructor',
    );
  }
}