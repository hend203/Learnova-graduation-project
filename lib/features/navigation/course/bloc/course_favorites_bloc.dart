// lib/features/navigation/course/bloc/course_favorites_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';

part 'course_favorites_event.dart';
part 'course_favorites_state.dart';

class CourseFavoritesBloc
    extends Bloc<CourseFavoritesEvent, CourseFavoritesState> {
  final ApiService _apiService = ApiService();
  final Set<String> _favoriteIds = {};

  CourseFavoritesBloc() : super(CourseFavoritesInitial()) {
    on<LoadCourseFavorites>(_onLoad);
    on<ToggleCourseFavorite>(_onToggle);
  }

  Future<void> _onLoad(
    LoadCourseFavorites event,
    Emitter<CourseFavoritesState> emit,
  ) async {
    emit(CourseFavoritesLoading());
    try {
      final favorites = await _apiService.getFavoriteCourses();
      _favoriteIds.clear();
      for (var course in favorites) {
        _favoriteIds.add(course['id']?.toString() ?? '');
      }
      emit(CourseFavoritesLoaded(Set.from(_favoriteIds)));
    } catch (e) {
      emit(CourseFavoritesError('Failed to load course favorites'));
    }
  }

  Future<void> _onToggle(
    ToggleCourseFavorite event,
    Emitter<CourseFavoritesState> emit,
  ) async {
    try {
      await _apiService.toggleCourseFavorite(event.courseId);

      if (_favoriteIds.contains(event.courseId)) {
        _favoriteIds.remove(event.courseId);
      } else {
        _favoriteIds.add(event.courseId);
      }

      emit(CourseFavoritesLoaded(Set.from(_favoriteIds)));
    } catch (e) {
      emit(CourseFavoritesError('Failed to toggle course favorite'));
    }
  }

  bool isFavorite(String courseId) => _favoriteIds.contains(courseId);
}
