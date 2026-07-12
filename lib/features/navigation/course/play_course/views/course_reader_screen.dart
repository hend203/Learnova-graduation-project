import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/features/navigation/books/book_reader/view/book_reader_screen.dart';
import 'package:learnova/features/navigation/course/chatbot/course_ai_floating_button.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/play_course/bloc/course_player_bloc.dart';
import 'package:learnova/features/navigation/course/play_course/bloc/course_player_event.dart';
import 'package:learnova/features/navigation/course/play_course/bloc/course_player_state.dart';
import 'package:learnova/features/navigation/course/play_course/models/lesson_model.dart';
import 'package:learnova/features/navigation/course/play_course/pip/course_pip_controller.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:video_player/video_player.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';

class CourseReaderScreen extends StatefulWidget {
  final CourseModel course;
  final int initialLessonIndex;
  final VideoPlayerController? existingController; // ← جديد
  final List<LessonModel>? lessons;

  const CourseReaderScreen({
    super.key,
    required this.course,
    this.initialLessonIndex = 0,
    this.existingController,
    this.lessons,
  });

  @override
  State<CourseReaderScreen> createState() => _CourseReaderScreenState();
}

class _CourseReaderScreenState extends State<CourseReaderScreen> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _showControls = true;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  List<LessonModel> _lessons = [];
  bool _isLoadingLessons = true;
  int _currentLessonIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentLessonIndex = widget.initialLessonIndex;
    final playerState = context.read<CoursePlayerBloc>().state;
    if (playerState is CoursePlayerVisible) {
      _currentLessonIndex = playerState.currentLessonIndex;
    }
    _loadCourseDetail();
  }

  Future<void> _loadCourseDetail() async {
    if (widget.lessons != null && widget.lessons!.isNotEmpty) {
      setState(() {
        _lessons = widget.lessons!;
        _isLoadingLessons = false;
      });

      if (widget.existingController != null) {
        _controller = widget.existingController;

        // ← اقرأ الـ savedPosition من CoursePipController
        final savedPos = CoursePipController.instance.savedPosition;
        if (savedPos > Duration.zero) {
          await _controller!.seekTo(savedPos);
          CoursePipController.instance.savedPosition = Duration.zero; // امسح
        }

        _controller!.addListener(() {
          if (mounted) {
            setState(() {
              _position = _controller!.value.position;
              _duration = _controller!.value.duration;
              _isPlaying = _controller!.value.isPlaying;
            });
          }
        });

        await _controller!.play();
        setState(() => _isPlaying = true);
      } else {
        _initVideo(_lessons[_currentLessonIndex].videoUrl);
      }
      return;
    }

    // السلوك العادي
    try {
      final course = await ApiService().getCourseDetail(widget.course.id);
      setState(() {
        _lessons = course.lessons ?? [];
        _isLoadingLessons = false;
      });
      if (_lessons.isNotEmpty) {
        _initVideo(_lessons[_currentLessonIndex].videoUrl);
      }
    } catch (e) {
      setState(() => _isLoadingLessons = false);
    }
  }

  Future<void> _initVideo(String url) async {
    await _controller?.dispose();
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await _controller!.initialize();

    // استرجع الـ progress لو رجعنا من mini player
    final playerState = context.read<CoursePlayerBloc>().state;
    if (playerState is CoursePlayerVisible &&
        playerState.currentLesson?.id == _lessons[_currentLessonIndex].id) {
      final savedProgress = playerState.progress;
      if (savedProgress > 0) {
        final seekTo = Duration(
          seconds: (_controller!.value.duration.inSeconds * savedProgress)
              .toInt(),
        );
        await _controller!.seekTo(seekTo);
      }
    }

    _controller!.addListener(() {
      if (mounted) {
        setState(() {
          _position = _controller!.value.position;
          _duration = _controller!.value.duration;
          _isPlaying = _controller!.value.isPlaying;
        });
        // sync progress مع الـ bloc
        if (_duration.inSeconds > 0) {
          context.read<CoursePlayerBloc>().add(
            UpdateCourseProgress(_position.inSeconds / _duration.inSeconds),
          );
        }
      }
    });

    setState(() {});
    _controller!.play();
    setState(() => _isPlaying = true);
  }

  void _playLesson(int index) {
    setState(() => _currentLessonIndex = index);
    print("SELECTED VIDEO = ${_lessons[index].videoUrl}");
    _initVideo(_lessons[index].videoUrl);
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    if (_isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
    setState(() => _isPlaying = !_isPlaying);
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  // في _CourseReaderScreenState

  void _onMinimize() {
    if (_controller == null || _lessons.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    // شغل الـ PiP
    CoursePipController.instance.show(
      context: context,
      controller: _controller!,
      course: widget.course,
      lesson: _lessons[_currentLessonIndex],
      lessonIndex: _currentLessonIndex,
      allLessons: _lessons,
    );

    // اعمل pop بدون dispose الـ controller
    _controller = null; // ← عشان الـ dispose مايعملش عليه
    Navigator.of(context).pop();
  }

  void _openLessonPdf(BuildContext context, LessonModel lesson) {
    // نفس منطق الـ Minimize بالظبط: شغّل mini player للفيديو الحالي
    if (_controller != null && _lessons.isNotEmpty) {
      CoursePipController.instance.show(
        context: context,
        controller: _controller!,
        course: widget.course,
        lesson: _lessons[_currentLessonIndex],
        lessonIndex: _currentLessonIndex,
        allLessons: _lessons,
      );
      _controller =
          null; // عشان الـ dispose في نهاية الشاشة ميقفلش الكونترولر اللي بقى في الـ PiP
    }

    final lessonAsBook = BookModel(
      id: lesson.id.toString(),
      title: lesson.title,
      author: widget.course.instructorName,
      cover: widget.course.thumbnail,
      category: widget.course.categoryName,
      pdf: lesson.pdfUrl,
      authorId: widget.course.instructorId ?? 0,
    );

    // بدل ما نرجع (pop) عادي، بنستبدل الشاشة الحالية بشاشة الـ PDF
    // فالفيديو فاضل عايش كـ mini player عن طريق CoursePipController
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BookReaderScreen(
          book: lessonAsBook,
          isCourse: true,
          courseId: widget.course.id.toString(),
        ),
      ),
    );
  }

  void _showSpeedMenu(BuildContext context) {
    final speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    double currentSpeed = _controller?.value.playbackSpeed ?? 1.0;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              Text(
                'Playback Speed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),

              // Speed buttons
              Wrap(
                spacing: 10.w,
                runSpacing: 10.h,
                children: speeds.map((speed) {
                  final isSelected = currentSpeed == speed;
                  return GestureDetector(
                    onTap: () {
                      setModalState(() => currentSpeed = speed);
                      _controller?.setPlaybackSpeed(speed);
                      setState(() {});
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryStart
                            : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryStart
                              : Colors.white24,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${speed}x',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  @override
  void dispose() {
    _controller?.dispose(); // هيكون null لو اتعمل minimize
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      extendBodyBehindAppBar: true, // ← جديد
      floatingActionButton: CourseAIFloatingActionButton(
        lessonId: _lessons.isNotEmpty ? _lessons[_currentLessonIndex].id : null,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      appBar: AppBar(
        backgroundColor: Colors.transparent, // ← شفاف
        elevation: 0,
        flexibleSpace: Stack(
          // ← background image في الـ AppBar
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.10,
                child: Image.asset(
                  'assets/images/top_trending.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white,
            size: 30,
          ),
          onPressed: _onMinimize,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.course.categoryName ?? 'Course',
              style: TextStyle(
                color: AppColors.primaryStart,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              _lessons.isNotEmpty
                  ? _lessons[_currentLessonIndex].title
                  : widget.course.title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // ← 3 نقط بتفتح الـ speed menu
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () => _showSpeedMenu(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: Image.asset(
                'assets/images/top_trending.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          // المحتوى الأساسي
          SafeArea(
            child: Column(
              children: [
                _buildVideoPlayer(),
                Expanded(
                  child: _isLoadingLessons
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _buildLessonsList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      color: Colors.black,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: GestureDetector(
          onTap: _toggleControls,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Video
              _controller != null && _controller!.value.isInitialized
                  ? VideoPlayer(_controller!)
                  : Container(
                      color: Colors.black,
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),

              // Controls overlay
              if (_showControls) ...[
                // Dark overlay
                Container(color: Colors.black.withOpacity(0.35)),

                // Play/Pause + Skip buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Previous lesson
                    IconButton(
                      icon: Icon(
                        Icons.skip_previous_rounded,
                        color: Colors.white,
                        size: 36.sp,
                      ),
                      onPressed: _currentLessonIndex > 0
                          ? () => _playLesson(_currentLessonIndex - 1)
                          : null,
                    ),
                    SizedBox(width: 20.w),
                    // Play/Pause
                    GestureDetector(
                      onTap: _togglePlayPause,
                      child: Container(
                        width: 64.w,
                        height: 64.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 20.w),
                    // Next lesson
                    IconButton(
                      icon: Icon(
                        Icons.skip_next_rounded,
                        color: Colors.white,
                        size: 36.sp,
                      ),
                      onPressed: _currentLessonIndex < _lessons.length - 1
                          ? () => _playLesson(_currentLessonIndex + 1)
                          : null,
                    ),
                  ],
                ),

                // Bottom: progress bar + time
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      // Progress bar
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          trackHeight: 2.5,
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 12,
                          ),
                        ),
                        child: Slider(
                          value: _duration.inSeconds > 0
                              ? _position.inSeconds / _duration.inSeconds
                              : 0.0,
                          onChanged: (value) {
                            _controller?.seekTo(
                              Duration(
                                seconds: (value * _duration.inSeconds).toInt(),
                              ),
                            );
                          },
                          activeColor: AppColors.primaryStart,
                          inactiveColor: Colors.white30,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                        ).copyWith(bottom: 8.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_position),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                              ),
                            ),
                            Text(
                              _formatDuration(_duration),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonsList() {
    final currentLesson = _lessons.isNotEmpty
        ? _lessons[_currentLessonIndex]
        : null;

    return Container(
      color: const Color(0xFF1A1A2E),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        itemCount: _lessons.length,
        itemBuilder: (context, index) {
          final lesson = _lessons[index];
          final isActive = index == _currentLessonIndex;

          return GestureDetector(
            onTap: () => _playLesson(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primaryStart.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12.r),
                border: isActive
                    ? Border.all(
                        color: AppColors.primaryStart.withOpacity(0.4),
                        width: 1,
                      )
                    : null,
              ),
              child: Row(
                children: [
                  // Play icon / number
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primaryStart
                          : Colors.white.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Title + duration
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.title,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isActive ? Colors.white : Colors.white70,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          lesson.formattedDuration,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // PDF badge لو في PDF
                  // PDF badge لو في PDF - دلوقتي tappable
                  if (lesson.pdfUrl != null)
                    GestureDetector(
                      onTap: () => _openLessonPdf(context, lesson),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          'PDF',
                          style: TextStyle(
                            color: Colors.red[300],
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
