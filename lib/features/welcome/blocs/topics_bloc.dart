import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';

part 'topics_event.dart';
part 'topics_state.dart';

class TopicsBloc extends Bloc<TopicsEvent, TopicsState> {
  TopicsBloc() : super(TopicsInitial()) {
    on<FetchTopics>(_onFetchTopics);
    on<ToggleTopic>(_onToggleTopic);
    on<SearchTopics>(_onSearchTopics);
  }

 Future<void> _onFetchTopics(
  FetchTopics event,
  Emitter<TopicsState> emit,
) async {
  emit(TopicsLoading());

  try {
    final api = ApiService();
    final topicsRaw = await api.getTopics();

    // نحول كل category جايه من الباك إند لشكل موحد فيه id, name, image
    final topics = topicsRaw.map<Map<String, dynamic>>((t) {
      return {
                'id': t['id'] as int,
          'name': t['name'] as String,
          'icon': t['icon'] as String? ?? 'heroicon-o-book-open',
          'image': 'https://picsum.photos/seed/${t['name']}/300/400',
      };
    }).toList();

    emit(TopicsLoaded(topics: topics, selectedTopics: const {}));
  } catch (e) {
    emit(TopicsError(message: e.toString()));
  }
}

  void _onToggleTopic(ToggleTopic event, Emitter<TopicsState> emit) {
    if (state is TopicsLoaded) {
      final currentState = state as TopicsLoaded;
      final newSelected = Set<String>.from(currentState.selectedTopics);

      if (newSelected.contains(event.topicName)) {
        newSelected.remove(event.topicName);
      } else {
        newSelected.add(event.topicName);
      }

      emit(
        TopicsLoaded(
          topics: currentState.topics,
          selectedTopics: newSelected,
          filteredTopics: currentState.filteredTopics, // احتفظ بيها
        ),
      );
    }
  }

  void _onSearchTopics(SearchTopics event, Emitter<TopicsState> emit) {
    if (state is TopicsLoaded) {
      final currentState = state as TopicsLoaded;
      final query = event.query.toLowerCase();

      final filtered = currentState.topics.where((topic) {
        return topic['name']!.toLowerCase().contains(query);
      }).toList();

      print('Filtered topics for query "$query": $filtered'); // Debugging
      emit(
        TopicsLoaded(
          topics: currentState.topics,
          filteredTopics: filtered,
          selectedTopics: currentState.selectedTopics,
        ),
      );
    }
  }

  // Future<List<Map<String, dynamic>>> _fetchTopicsFromGoogleBooks() async {
  //   // صور ثابتة من Picsum بـ seed مختلف لكل topic
  //   final topicsData = [
  //     {'name': 'Novel', 'image': 'https://picsum.photos/seed/novel/300/400'},
  //     {
  //       'name': 'Science & Tech',
  //       'image': 'https://picsum.photos/seed/science/300/400',
  //     },
  //     {
  //       'name': 'History',
  //       'image': 'https://picsum.photos/seed/history/300/400',
  //     },
  //     {
  //       'name': 'Biographies',
  //       'image': 'https://picsum.photos/seed/bio/300/400',
  //     },
  //     {
  //       'name': 'Self Help',
  //       'image': 'https://picsum.photos/seed/selfhelp/300/400',
  //     },
  //     {
  //       'name': 'Programming',
  //       'image': 'https://picsum.photos/seed/programming/300/400',
  //     },
  //     {
  //       'name': 'Inspirational',
  //       'image': 'https://picsum.photos/seed/inspire/300/400',
  //     },
  //     {'name': 'Comedy', 'image': 'https://picsum.photos/seed/comedy/300/400'},
  //     {'name': 'Horror', 'image': 'https://picsum.photos/seed/horror/300/400'},
  //     {'name': 'Kids', 'image': 'https://picsum.photos/seed/kids/300/400'},
  //   ];

  //   return topicsData;
  // }
}
