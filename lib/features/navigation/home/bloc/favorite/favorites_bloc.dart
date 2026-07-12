import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';
part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final ApiService _apiService = ApiService();
  final Set<String> _favoriteIds = {};

  FavoritesBloc() : super(FavoritesInitial()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(FavoritesLoading());
    try {
      final favorites = await _apiService.getFavoriteBooks();
      _favoriteIds.clear();
      for (var book in favorites) {
        _favoriteIds.add(book['id']?.toString() ?? '');
      }
      emit(FavoritesLoaded(Set.from(_favoriteIds)));
    } catch (e) {
      emit(FavoritesError('Failed to load favorites'));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      await _apiService.toggleBookFavorite(event.bookId);

      if (_favoriteIds.contains(event.bookId)) {
        _favoriteIds.remove(event.bookId);
      } else {
        _favoriteIds.add(event.bookId);
      }

      emit(FavoritesLoaded(Set.from(_favoriteIds)));
    } catch (e) {
      emit(FavoritesError('Failed to toggle favorite'));
    }
  }

  bool isFavorite(String bookId) => _favoriteIds.contains(bookId);
}
