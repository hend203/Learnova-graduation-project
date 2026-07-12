part of 'topics_bloc.dart';

abstract class TopicsEvent extends Equatable {
  const TopicsEvent();

  @override
  List<Object> get props => [];
}

class FetchTopics extends TopicsEvent {}

class ToggleTopic extends TopicsEvent {
  final String topicName;

  const ToggleTopic(this.topicName);

  @override
  List<Object> get props => [topicName];
}

class SearchTopics extends TopicsEvent {
  final String query;

  const SearchTopics(this.query);

  @override
  List<Object> get props => [query];
}
