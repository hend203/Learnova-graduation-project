// lib/features/navigation/books/book_detail/models/review_model.dart

class ReviewModel {
  final int id;
  final int rating;
  final String comment;
  final String userName;
  final String? userPhoto;
  final String? createdAt;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    required this.userName,
    this.userPhoto,
    this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      rating: json['rating'],
      comment: json['comment'] ?? '',
      userName: json['user_name'] ?? 'Anonymous',
      userPhoto: json['user_photo'],
      createdAt: json['created_at'],
    );
  }
}
