// lib/features/navigation/course/play_course/bloc/course_player_event.dart

import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/models/lesson_model.dart';

abstract class CoursePlayerEvent {}

class StartCourseEvent extends CoursePlayerEvent {
  final CourseModel course;
  final LessonModel lesson;
  final int lessonIndex;
  StartCourseEvent({
    required this.course,
    required this.lesson,
    required this.lessonIndex,
  });
}

class HideCoursePlayerEvent extends CoursePlayerEvent {}

class ToggleCoursePlayEvent extends CoursePlayerEvent {}

class UpdateCourseProgress extends CoursePlayerEvent {
  final double progress;
  UpdateCourseProgress(this.progress);
}

class SyncCoursePlayerEvent extends CoursePlayerEvent {
  final CourseModel course;
  final LessonModel lesson;
  final int lessonIndex;
  final bool isPlaying;
  final double progress;

  SyncCoursePlayerEvent({
    required this.course,
    required this.lesson,
    required this.lessonIndex,
    required this.isPlaying,
    required this.progress,
  });
}
