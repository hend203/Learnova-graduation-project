import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/home/bloc/home/home_event.dart';
import 'package:learnova/features/navigation/home/bloc/home/home_state.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ApiService _apiService;

  HomeBloc(this._apiService) : super(HomeInitial()) {
    on<FetchHomeBooks>(_onFetchBooks);
  }

  Future<void> _onFetchBooks(
    FetchHomeBooks event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());

    try {
      // ── 1. جيبي كل الكتب ──
      final data = await _apiService.getAllBooks();
      final books = data.map((json) => BookModel.fromJson(json)).toList();

      // ── 2. جيبي الـ topics المختارة ──
      final selectedTopics = await PreferencesHelper.getSelectedTopics();

      // ── 3. فلتري الكتب بالـ category ──
      List<BookModel> recommended = [];
      if (selectedTopics.isNotEmpty) {
        recommended = books.where((book) {
          final category = book.category?.toLowerCase() ?? '';
          return selectedTopics.any(
            (topic) => category.contains(topic.toLowerCase()),
          );
        }).toList();
      }

      // لو مفيش match → خدي أول 10 كتب كـ fallback
      if (recommended.isEmpty) {
        recommended = books.take(10).toList();
      }

      emit(HomeLoaded(books: books, recommendedBooks: recommended));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }
}
