import '../entities/book_entity.dart';
import '../entities/category_entity.dart';
 
abstract class BooksRepo {
  Future<List<CategoryEntity>> getCategories();
  Future<List<BookEntity>> getNewReleaseBooks();
  Future<List<BookEntity>> getTrendingBooks();
  Future<List<BookEntity>> getEditorPickBooks();
  Future<void> logListen(String bookId);
}