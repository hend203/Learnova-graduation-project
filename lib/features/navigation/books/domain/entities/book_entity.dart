import 'package:equatable/equatable.dart';
 
class BookEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? coverImage;
  final String? authorName;
  final bool isFavorite;
  final bool isBlocked;
  final int? listenCount;
 
  const BookEntity({
    required this.id,
    required this.title,
    this.description,
    this.coverImage,
    this.authorName,
    this.isFavorite = false,
    this.isBlocked = false,
    this.listenCount,
  });
 
  @override
  List<Object?> get props => [
        id,
        title,
        description,
        coverImage,
        authorName,
        isFavorite,
        isBlocked,
        listenCount,
      ];
}