// lib/features/navigation/course/bloc/course_favorites_state.dart

part of 'course_favorites_bloc.dart';

abstract class CourseFavoritesState {}

class CourseFavoritesInitial extends CourseFavoritesState {}

class CourseFavoritesLoading extends CourseFavoritesState {}

class CourseFavoritesLoaded extends CourseFavoritesState {
  final Set<String> favoriteIds;
  CourseFavoritesLoaded(this.favoriteIds);
}

class CourseFavoritesError extends CourseFavoritesState {
  final String message;
  CourseFavoritesError(this.message);
}