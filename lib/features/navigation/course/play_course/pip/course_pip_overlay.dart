// lib/features/navigation/course/play_course/pip/course_pip_overlay.dart

import 'package:flutter/material.dart';
import 'package:learnova/features/navigation/course/play_course/pip/course_pip_controller.dart';
import 'package:learnova/features/navigation/course/play_course/views/course_reader_screen.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CoursePipOverlay extends StatefulWidget {
  final CoursePipController pipController;
  const CoursePipOverlay({super.key, required this.pipController});

  @override
  State<CoursePipOverlay> createState() => _CoursePipOverlayState();
}

class _CoursePipOverlayState extends State<CoursePipOverlay> {
  Offset _position = const Offset(16, 100);
  @override
  void initState() {
    super.initState();

    final pip = widget.pipController;
    if (pip.isPlaying && pip.videoController != null) {
      pip.videoController!.play();
    }

    // ← احفظ الـ position كل frame
    pip.videoController?.addListener(() {
      if (pip.videoController != null) {
        pip.savedPosition = pip.videoController!.value.position; // ← احفظ
      }
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.pipController.videoController;
    final screenW = MediaQuery.of(context).size.width;

    final pipW = 200.0;
    final pipH = 120.0;

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        // Drag
        onPanUpdate: (details) {
          setState(() {
            _position = Offset(
              (_position.dx + details.delta.dx).clamp(0, screenW - pipW),
              (_position.dy + details.delta.dy).clamp(
                0,
                MediaQuery.of(context).size.height - pipH - 100,
              ),
            );
          });
        },

        // Tap → فتح الـ full screen
        onTap: () {
          final pip = widget.pipController;

          // ← احفظ الـ position قبل أي حاجة
          pip.videoController?.pause();
          pip.savedPosition =
              pip.videoController?.value.position ?? Duration.zero;

          pip.hide(); // ← بعد ما حفظنا

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseReaderScreen(
                course: pip.currentCourse!,
                initialLessonIndex: pip.currentLessonIndex,
                existingController: pip.videoController,
                lessons: pip.lessons,
              ),
            ),
          );
        },

        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(12.r),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: pipW,
            height: pipH,
            child: Stack(
              children: [
                // الفيديو
                if (ctrl != null && ctrl.value.isInitialized)
                  SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: ctrl.value.size.width,
                        height: ctrl.value.size.height,
                        child: VideoPlayer(ctrl),
                      ),
                    ),
                  )
                else
                  Container(
                    color: Colors.black,
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),

                // overlay شفاف فوق الفيديو
                Container(color: Colors.black.withOpacity(0.25)),

                // زرار play/pause في النص
                Center(
                  child: GestureDetector(
                    onTap: () {
                      if (ctrl == null) return;
                      setState(() {
                        ctrl.value.isPlaying ? ctrl.pause() : ctrl.play();
                      });
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Icon(
                        ctrl != null && ctrl.value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),

                // زرار Close في الكورنر
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () {
                      ctrl?.pause();
                      widget.pipController.hide();
                    },
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ),

                // اسم الدرس في الأسفل
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                    child: Text(
                      widget.pipController.currentLesson?.title ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
