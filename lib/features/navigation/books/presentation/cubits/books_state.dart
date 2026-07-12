import 'package:equatable/equatable.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/entities/category_entity.dart';
 
abstract class BooksState extends Equatable {
  const BooksState();
 
  @override
  List<Object?> get props => [];
}
 
class BooksInitial extends BooksState {}
 
class BooksLoading extends BooksState {}
 
// ─── Discover Page State ─────────────────────────────
class DiscoverSuccess extends BooksState {
  final List<CategoryEntity> categories;
  final List<BookEntity> newReleaseBooks;
  final List<BookEntity> trendingBooks;
  final List<BookEntity> editorPickBooks;
 
  const DiscoverSuccess({
    required this.categories,
    required this.newReleaseBooks,
    required this.trendingBooks,
    required this.editorPickBooks,
  });
 
  @override
  List<Object?> get props => [
        categories,
        newReleaseBooks,
        trendingBooks,
        editorPickBooks,
      ];
}
 
class BooksFailure extends BooksState {
  final String errorMessage;
 
  const BooksFailure(this.errorMessage);
 
  @override
  List<Object?> get props => [errorMessage];
}
 