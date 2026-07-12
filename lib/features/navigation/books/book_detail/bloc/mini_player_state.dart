import 'package:learnova/features/navigation/home/models/book_model.dart';

class MiniPlayerState {
  final BookModel? currentBook;
  final bool isPlaying;
  final double progress;
  final double speed;
  final bool showMiniPlayer;

  const MiniPlayerState({
    this.currentBook,
    this.isPlaying = false,
    this.progress = 0.0,
    this.speed = 0.45,
    this.showMiniPlayer = false,
  });

  MiniPlayerState copyWith({
    BookModel? currentBook,
    bool? isPlaying,
    double? progress,
    double? speed,
    bool? showMiniPlayer,
  }) {
    return MiniPlayerState(
      currentBook: currentBook ?? this.currentBook,
      isPlaying: isPlaying ?? this.isPlaying,
      progress: progress ?? this.progress,
      speed: speed ?? this.speed,
      showMiniPlayer: showMiniPlayer ?? this.showMiniPlayer,
    );
  }
}

class MiniPlayerHidden extends MiniPlayerState {
  const MiniPlayerHidden() : super();
}

class MiniPlayerVisible extends MiniPlayerState {
  const MiniPlayerVisible({
    required BookModel book,
    super.isPlaying,
    super.progress,
    super.speed,
  }) : super(
         currentBook: book,
         showMiniPlayer: true,
       );
}
