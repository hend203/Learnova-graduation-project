// lib/features/navigation/course/bloc/course_favorites_event.dart

part of 'course_favorites_bloc.dart';

abstract class CourseFavoritesEvent {}

class LoadCourseFavorites extends CourseFavoritesEvent {}

class ToggleCourseFavorite extends CourseFavoritesEvent {
  final String courseId;
  ToggleCourseFavorite(this.courseId);
}