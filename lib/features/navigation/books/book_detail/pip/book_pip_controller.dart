// lib/features/navigation/books/book_detail/pip/book_pip_controller.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/tts_service.dart';
import 'package:learnova/features/navigation/books/book_detail/view/media_player_screen.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

// ─── Controller ───────────────────────────────────────────────
class BookPipController extends ChangeNotifier {
  static final BookPipController instance = BookPipController._();
  BookPipController._();

  OverlayEntry? _overlayEntry;

  BookModel? currentBook;
  bool isPlaying = false;
  double progress = 0.0;
  double speed = 0.45;
  String bookText = '';
  int currentIndex = 0;

  bool get isVisible => _overlayEntry != null;

  void show({
    required BuildContext context,
    required BookModel book,
    required String text,
    required bool playing,
    required double currentProgress,
    required double currentSpeed,
    required int charIndex,
  }) {
    hide();

    currentBook = book;
    bookText = text;
    isPlaying = playing;
    progress = currentProgress;
    speed = currentSpeed;
    currentIndex = charIndex;

    // // ابدأ TTS لو كان شغال
    // if (isPlaying && text.isNotEmpty) {
    //   final remaining = text.substring(charIndex);
    //   TtsService.speak(remaining);
    // }

    _overlayEntry = OverlayEntry(
      builder: (_) => BookPipOverlay(pipController: this),
    );

    Overlay.of(context).insert(_overlayEntry!);
    notifyListeners();
  }

  void hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    notifyListeners();
  }

  void updateProgress(double p, int index) {
    progress = p;
    currentIndex = index;
    _overlayEntry?.markNeedsBuild();
  }

  void togglePlay() {
    isPlaying = !isPlaying;
    if (isPlaying) {
      final remaining = bookText.substring(currentIndex);
      TtsService.speak(remaining);
    } else {
      TtsService.pause();
    }
    _overlayEntry?.markNeedsBuild();
  }

  @override
  void dispose() {
    hide();
    super.dispose();
  }
}

// ─── Overlay Widget ───────────────────────────────────────────
class BookPipOverlay extends StatefulWidget {
  final BookPipController pipController;
  const BookPipOverlay({super.key, required this.pipController});

  @override
  State<BookPipOverlay> createState() => _BookPipOverlayState();
}

class _BookPipOverlayState extends State<BookPipOverlay> {
  Offset _position = const Offset(16, 100);

  static const double pipW = 220;
  static const double pipH = 72;

  @override
  void initState() {
    super.initState();

    // لو الـ TTS مش شغال وفيه نص، ابدأ
    final pip = widget.pipController;
    if (pip.isPlaying && !TtsService.isSpeaking && pip.bookText.isNotEmpty) {
      final remaining = pip.bookText.substring(pip.currentIndex);
      TtsService.speak(remaining);
    }

    TtsService.onProgress((start, end, totalLength) {
      if (!mounted) return;
      final pip = widget.pipController;
      if (pip.bookText.isEmpty) return;
      pip.currentIndex = pip.currentIndex + (end - start);
      pip.progress = (pip.currentIndex / pip.bookText.length).clamp(0.0, 1.0);
      setState(() {});
    });

    TtsService.onComplete(() {
      if (!mounted) return;
      setState(() => widget.pipController.isPlaying = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pip = widget.pipController;
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        Positioned(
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
                    screenH - pipH - 100,
                  ),
                );
              });
            },

            // Tap → فتح الـ full screen
            onTap: () {
              final pip = widget.pipController;

              // ← وقف الـ TTS وسجل الـ position الحالي قبل أي حاجة
              TtsService.pause();
              pip.isPlaying = true; // ← هيكمل في الـ full screen

              pip.hide();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MediaPlayerScreen(book: pip.currentBook!, autoPlay: true),
                ),
              );
            },

            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(16.r),
              color: const Color(0xFF1C1C1E),
              child: SizedBox(
                width: pipW,
                height: pipH,
                child: Row(
                  children: [
                    SizedBox(width: 10.w),

                    // غلاف الكتاب
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: Image.network(
                        pip.currentBook?.cover ?? '',
                        width: 44.w,
                        height: 52.h,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 44.w,
                          height: 52.h,
                          color: Colors.white12,
                          child: const Icon(
                            Icons.book,
                            color: Colors.white54,
                            size: 20,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 8.w),

                    // اسم الكتاب + progress bar
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pip.currentBook?.title ?? '',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          // Progress bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: LinearProgressIndicator(
                              value: pip.progress,
                              backgroundColor: Colors.white12,
                              valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFFF5C7A),
                              ),
                              minHeight: 3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Play / Pause
                    IconButton(
                      icon: Icon(
                        pip.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                      onPressed: () {
                        setState(() => pip.togglePlay());
                      },
                    ),

                    // Close
                    GestureDetector(
                      onTap: () {
                        TtsService.stop();
                        pip.hide();
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 8.w),
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.white12,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white54,
                          size: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
