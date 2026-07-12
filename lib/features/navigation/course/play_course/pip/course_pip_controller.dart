// lib/features/navigation/course/play_course/pip/course_pip_controller.dart

import 'package:flutter/material.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/models/lesson_model.dart';
import 'package:learnova/features/navigation/course/play_course/pip/course_pip_overlay.dart';
import 'package:video_player/video_player.dart';

class CoursePipController extends ChangeNotifier {
  static final CoursePipController instance = CoursePipController._();
  CoursePipController._();

  OverlayEntry? _overlayEntry;
  VideoPlayerController? videoController;

  CourseModel? currentCourse;
  LessonModel? currentLesson;
  int currentLessonIndex = 0;
  Duration savedPosition = Duration.zero;
  List<LessonModel> lessons = [];

  bool get isVisible => _overlayEntry != null;
  bool isPlaying = false;

  void show({
    required BuildContext context,
    required VideoPlayerController controller,
    required CourseModel course,
    required LessonModel lesson,
    required int lessonIndex,
    required List<LessonModel> allLessons,
  }) {
    hide(); // امسح القديم لو موجود

    videoController = controller;
    currentCourse = course;
    currentLesson = lesson;
    currentLessonIndex = lessonIndex;
    lessons = allLessons;
    isPlaying = controller.value.isPlaying;

    _overlayEntry = OverlayEntry(
      builder: (_) => CoursePipOverlay(pipController: this),
    );

    Overlay.of(context).insert(_overlayEntry!);
    notifyListeners();
  }

  void hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    notifyListeners();
  }

  @override
  void dispose() {
    hide();
    super.dispose();
  }
}
