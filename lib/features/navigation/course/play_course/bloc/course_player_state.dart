// lib/features/navigation/course/play_course/bloc/course_player_state.dart

import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/models/lesson_model.dart';

class CoursePlayerState {
  final CourseModel? currentCourse;
  final LessonModel? currentLesson;
  final int currentLessonIndex;
  final bool isPlaying;
  final double progress;
  final bool showMiniPlayer;

  const CoursePlayerState({
    this.currentCourse,
    this.currentLesson,
    this.currentLessonIndex = 0,
    this.isPlaying = false,
    this.progress = 0.0,
    this.showMiniPlayer = false,
  });
}

class CoursePlayerHidden extends CoursePlayerState {
  const CoursePlayerHidden() : super();
}

class CoursePlayerVisible extends CoursePlayerState {
  const CoursePlayerVisible({
    required CourseModel course,
    required LessonModel lesson,
    required int lessonIndex,
    super.isPlaying,
    super.progress,
  }) : super(
         currentCourse: course,
         currentLesson: lesson,
         currentLessonIndex: lessonIndex,
         showMiniPlayer: true,
       );
}
