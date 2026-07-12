import 'package:equatable/equatable.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<BookModel> books;
  final List<BookModel> recommendedBooks;

  const HomeLoaded({required this.books, this.recommendedBooks = const []});

  @override
  List<Object> get props => [books, recommendedBooks];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object> get props => [message];
}
