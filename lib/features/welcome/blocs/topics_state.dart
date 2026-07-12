part of 'topics_bloc.dart';

abstract class TopicsState extends Equatable {
  const TopicsState();

  @override
  List<Object?> get props => [];
}

class TopicsInitial extends TopicsState {}

class TopicsLoading extends TopicsState {}

class TopicsLoaded extends TopicsState {
  final List<Map<String, dynamic>> topics;
  final List<Map<String, dynamic>> filteredTopics;
  final Set<String> selectedTopics;

  const TopicsLoaded({
    required this.topics,
    List<Map<String, dynamic>>? filteredTopics,
    this.selectedTopics = const {},
  }) : filteredTopics = filteredTopics ?? topics;

  @override
  List<Object?> get props => [topics, filteredTopics, selectedTopics];
}

class TopicsError extends TopicsState {
  final String message;

  const TopicsError({required this.message});

  @override
  List<Object?> get props => [message];
}
