import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repos/books_repo.dart';
import 'books_state.dart';
 
class BooksCubit extends Cubit<BooksState> {
  final BooksRepo _booksRepo;
 
  BooksCubit(this._booksRepo) : super(BooksInitial());
 
  // ─── Load Discover Page (كل السكشنز دفعة واحدة) ──
  Future<void> loadDiscover() async {
    emit(BooksLoading());
    try {
      final results = await Future.wait([
        _booksRepo.getCategories(),
        _booksRepo.getNewReleaseBooks(),
        _booksRepo.getTrendingBooks(),
        _booksRepo.getEditorPickBooks(),
      ]);
 
      emit(DiscoverSuccess(
        categories: results[0] as dynamic,
        newReleaseBooks: results[1] as dynamic,
        trendingBooks: results[2] as dynamic,
        editorPickBooks: results[3] as dynamic,
      ));
    } catch (e) {
      emit(BooksFailure(e.toString()));
    }
  }
 
  // ─── Log Listen ──────────────────────────────
  Future<void> logListen(String bookId) async {
    try {
      await _booksRepo.logListen(bookId);
    } catch (_) {}
  }
}
 