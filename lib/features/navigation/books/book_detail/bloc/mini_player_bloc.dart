import 'package:flutter_bloc/flutter_bloc.dart';
import 'mini_player_event.dart';
import 'mini_player_state.dart';

class MiniPlayerBloc extends Bloc<MiniPlayerEvent, MiniPlayerState> {
  MiniPlayerBloc() : super(const MiniPlayerHidden()) {
    on<StartBookEvent>(_onStartBook);
    on<HideMiniPlayerEvent>(_onHide);
    on<TogglePlayEvent>(_onTogglePlay);
    on<UpdateProgress>(_onUpdateProgress);
    on<UpdateSpeed>(_onUpdateSpeed);
    on<UpdatePlayingState>(_onUpdatePlayingState);
    on<SyncMiniPlayerEvent>(_onSync);
  }

  void _onStartBook(StartBookEvent event, Emitter<MiniPlayerState> emit) {
    emit(
      MiniPlayerVisible(
        book: event.book,
        isPlaying: true,
        progress: 0.0,
        speed: 0.45,
      ),
    );
  }

  void _onHide(HideMiniPlayerEvent event, Emitter<MiniPlayerState> emit) {
    emit(const MiniPlayerHidden());
  }

  void _onTogglePlay(TogglePlayEvent event, Emitter<MiniPlayerState> emit) {
    if (state is MiniPlayerVisible) {
      final current = state as MiniPlayerVisible;
      emit(
        MiniPlayerVisible(
          book: current.currentBook!,
          isPlaying: !current.isPlaying,
          progress: current.progress,
          speed: current.speed,
        ),
      );
    }
  }

  void _onUpdateProgress(UpdateProgress event, Emitter<MiniPlayerState> emit) {
    if (state is MiniPlayerVisible) {
      final current = state as MiniPlayerVisible;
      emit(
        MiniPlayerVisible(
          book: current.currentBook!,
          isPlaying: current.isPlaying,
          progress: event.progress,
          speed: current.speed,
        ),
      );
    }
  }

  void _onUpdateSpeed(UpdateSpeed event, Emitter<MiniPlayerState> emit) {
    if (state is MiniPlayerVisible) {
      final current = state as MiniPlayerVisible;
      emit(
        MiniPlayerVisible(
          book: current.currentBook!,
          isPlaying: current.isPlaying,
          progress: current.progress,
          speed: event.speed,
        ),
      );
    }
  }

  void _onUpdatePlayingState(
    UpdatePlayingState event,
    Emitter<MiniPlayerState> emit,
  ) {
    if (state is MiniPlayerVisible) {
      final current = state as MiniPlayerVisible;
      emit(
        MiniPlayerVisible(
          book: current.currentBook!,
          isPlaying: event.isPlaying,
          progress: current.progress,
          speed: current.speed,
        ),
      );
    }
  }

  void _onSync(SyncMiniPlayerEvent event, Emitter<MiniPlayerState> emit) {
    emit(
      MiniPlayerVisible(
        book: event.book,
        isPlaying: event.isPlaying,
        progress: event.progress,
        speed: event.speed,
      ),
    );
  }
}
