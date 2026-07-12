import 'package:dio/dio.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repos/books_repo.dart';
import '../models/book_model.dart';
import '../models/category_model.dart';
 
class BooksRepoImpl implements BooksRepo {
  final Dio _dio;
  BooksRepoImpl(this._dio);
 
  @override
  Future<List<CategoryEntity>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final List<dynamic> data = _extractList(response.data);
      return data.asMap().entries
          .map((e) => CategoryModel.fromJson(e.value, e.key))
          .toList();
    } on DioException catch (e) { throw _handleError(e); }
  }
 
  @override
  Future<List<BookEntity>> getNewReleaseBooks() async {
    try {
      final response = await _dio.get('/books', queryParameters: {'type': 'new_release'});
      return _parseBooks(response.data);
    } on DioException catch (e) { throw _handleError(e); }
  }
 
  @override
  Future<List<BookEntity>> getTrendingBooks() async {
    try {
      final response = await _dio.get('/books', queryParameters: {'type': 'trending'});
      return _parseBooks(response.data);
    } on DioException catch (e) { throw _handleError(e); }
  }
 
  @override
  Future<List<BookEntity>> getEditorPickBooks() async {
    try {
      final response = await _dio.get('/books', queryParameters: {'type': 'editor_pick'});
      return _parseBooks(response.data);
    } on DioException catch (e) { throw _handleError(e); }
  }
 
  @override
  Future<void> logListen(String bookId) async {
    try {
      await _dio.post('/books/$bookId/listen');
    } on DioException catch (e) { throw _handleError(e); }
  }
 
  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    return data['data'] ?? data['books'] ?? data['categories'] ?? [];
  }
 
  List<BookEntity> _parseBooks(dynamic data) {
    return _extractList(data)
        .map((json) => BooksModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
 
  Exception _handleError(DioException e) {
    final msg = e.response?.data?['message'] ?? e.message ?? 'Unknown error';
    return Exception(msg);
  }
}
 