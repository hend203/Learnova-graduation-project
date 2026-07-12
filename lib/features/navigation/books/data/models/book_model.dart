import '../../domain/entities/book_entity.dart';
 
class BooksModel extends BookEntity {
  const BooksModel({
    required super.id,
    required super.title,
    super.description,
    super.coverImage,
    super.authorName,
    super.isFavorite,
    super.isBlocked,
    super.listenCount,
  });
 
  
  factory BooksModel.fromJson(Map<String, dynamic> json) {
    return BooksModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      coverImage: json['cover_image'] ?? json['image'] ?? json['coverImage'],
      authorName: json['author']?['name'] ?? json['authorName'],
      isFavorite: json['is_favorite'] ?? false,
      isBlocked: json['is_blocked'] ?? false,
      listenCount: json['listen_count'],
    );
  }
 
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'cover_image': coverImage,
      'authorName': authorName,
      'is_favorite': isFavorite,
      'is_blocked': isBlocked,
      'listen_count': listenCount,
    };
  }
}
 