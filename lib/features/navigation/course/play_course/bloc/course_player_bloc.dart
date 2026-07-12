// lib/features/navigation/course/play_course/bloc/course_player_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'course_player_event.dart';
import 'course_player_state.dart';

class CoursePlayerBloc extends Bloc<CoursePlayerEvent, CoursePlayerState> {
  CoursePlayerBloc() : super(const CoursePlayerHidden()) {
    on<StartCourseEvent>(_onStart);
    on<HideCoursePlayerEvent>(_onHide);
    on<ToggleCoursePlayEvent>(_onToggle);
    on<UpdateCourseProgress>(_onUpdateProgress);
    on<SyncCoursePlayerEvent>(_onSync);
  }

  void _onStart(StartCourseEvent event, Emitter<CoursePlayerState> emit) {
    emit(
      CoursePlayerVisible(
        course: event.course,
        lesson: event.lesson,
        lessonIndex: event.lessonIndex,
        isPlaying: true,
        progress: 0.0,
      ),
    );
  }

  void _onHide(HideCoursePlayerEvent event, Emitter<CoursePlayerState> emit) {
    emit(const CoursePlayerHidden());
  }

  void _onToggle(ToggleCoursePlayEvent event, Emitter<CoursePlayerState> emit) {
    if (state is CoursePlayerVisible) {
      final current = state as CoursePlayerVisible;
      emit(
        CoursePlayerVisible(
          course: current.currentCourse!,
          lesson: current.currentLesson!,
          lessonIndex: current.currentLessonIndex,
          isPlaying: !current.isPlaying,
          progress: current.progress,
        ),
      );
    }
  }

  void _onUpdateProgress(
    UpdateCourseProgress event,
    Emitter<CoursePlayerState> emit,
  ) {
    if (state is CoursePlayerVisible) {
      final current = state as CoursePlayerVisible;
      emit(
        CoursePlayerVisible(
          course: current.currentCourse!,
          lesson: current.currentLesson!,
          lessonIndex: current.currentLessonIndex,
          isPlaying: current.isPlaying,
          progress: event.progress,
        ),
      );
    }
  }

  void _onSync(SyncCoursePlayerEvent event, Emitter<CoursePlayerState> emit) {
    emit(
      CoursePlayerVisible(
        course: event.course,
        lesson: event.lesson,
        lessonIndex: event.lessonIndex,
        isPlaying: event.isPlaying,
        progress: event.progress,
      ),
    );
  }
}
