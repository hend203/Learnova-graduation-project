import 'package:learnova/features/navigation/home/models/book_model.dart';

abstract class MiniPlayerEvent {}

class StartBookEvent extends MiniPlayerEvent {
  final BookModel book;
  StartBookEvent(this.book);
}

class ShowMiniPlayerEvent extends MiniPlayerEvent {}

class HideMiniPlayerEvent extends MiniPlayerEvent {}

class TogglePlayEvent extends MiniPlayerEvent {}

class UpdateProgress extends MiniPlayerEvent {
  final double progress;
  UpdateProgress(this.progress);
}

class UpdateSpeed extends MiniPlayerEvent {
  final double speed;
  UpdateSpeed(this.speed);
}

class UpdatePlayingState extends MiniPlayerEvent {
  final bool isPlaying;
  UpdatePlayingState(this.isPlaying);
}
// في mini_player_event.dart، ضيفي:
class SyncMiniPlayerEvent extends MiniPlayerEvent {
  final BookModel book;
  final bool isPlaying;
  final double progress;
  final double speed;

  SyncMiniPlayerEvent({
    required this.book,
    required this.isPlaying,
    required this.progress,
    required this.speed,
  });
}