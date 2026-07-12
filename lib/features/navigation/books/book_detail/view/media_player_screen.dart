// lib/features/navigation/home/media_player/views/media_player_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/tts_service.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_bloc.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_event.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_state.dart';
import 'package:learnova/features/navigation/books/book_detail/pip/book_pip_controller.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/media_player/book_cover_card.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/media_player/media_player_app_bar.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/media_player/player_controls.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/media_player/player_loading_error_view.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/media_player/player_progress_bar.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class MediaPlayerScreen extends StatefulWidget {
  final BookModel book;
  final bool autoPlay;
  const MediaPlayerScreen({
    super.key,
    required this.book,
    this.autoPlay = false,
  });

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _errorMessage;

  double _displaySpeed = 1.00;
  double _actualSpeed = 0.45;

  double _progress = 0.0;
  String _currentTime = '00:00';
  String _totalTime = '--:--';
  int _totalChars = 0;
  bool _isDragging = false;
  String _bookText = '';
  int _currentIndex = 0;
  int _baseIndex = 0;

  static const _displaySpeeds = [
    0.25,
    0.50,
    0.75,
    1.00,
    1.25,
    1.50,
    1.75,
    2.00,
  ];
  static const _actualSpeeds = [0.15, 0.25, 0.35, 0.55, 0.80, 1.00, 1.10, 1.20];

  @override
  @override
  void initState() {
    super.initState();
    TtsService.init();

    // ← اقرأ من BookPipController لو موجود (رجعنا من PiP)
    final pip = BookPipController.instance;
    if (pip.isVisible && pip.currentBook?.id == widget.book.id) {
      _isPlaying = pip.isPlaying;
      _progress = pip.progress;
      _actualSpeed = pip.speed;
      _currentIndex = pip.currentIndex;
      _baseIndex = pip.currentIndex;
      pip.hide(); // ← أخفي الـ PiP لأننا فتحنا الـ full screen
    } else {
      // السلوك القديم من الـ Bloc
      final miniState = context.read<MiniPlayerBloc>().state;
      if (miniState is MiniPlayerVisible) {
        _isPlaying = miniState.isPlaying;
        _progress = miniState.progress;
        _actualSpeed = miniState.speed;
      }
    }

    _loadPdfText();

    TtsService.onComplete(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _progress = 1.0;
          _currentTime = _totalTime;
        });
      }
    });

    TtsService.onProgress((start, end, totalLength) {
      if (mounted && !_isDragging && totalLength > 0 && _totalChars > 0) {
        _currentIndex = _baseIndex + end;
        final newProgress = (_currentIndex / _totalChars).clamp(0.0, 1.0);
        setState(() {
          _progress = newProgress;
          final elapsedSeconds =
              (newProgress * (_totalChars * 0.05 / _actualSpeed)).round();
          _currentTime = _formatTime(elapsedSeconds);
        });
      }
    });
  }

  Future<void> _loadPdfText() async {
    final pdfUrl = widget.book.pdf;

    if (pdfUrl == null || pdfUrl.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'No PDF available for this book.';
      });
      return;
    }

    try {
      // ← جاي من PiP: استخدم النص المحفوظ في BookPipController مباشرة
      final pip = BookPipController.instance;
      // ← بس شوفي إن الـ id متطابق والنص موجود
      if (pip.bookText.isNotEmpty && pip.currentBook?.id == widget.book.id) {
        _bookText = pip.bookText;
        _totalChars = _bookText.length;
        _currentIndex = pip.currentIndex; // ← تأكد منه هنا برضو
        _baseIndex = _currentIndex;
        _progress = pip.progress;
        pip.bookText = '';
        final totalSeconds = (_totalChars * 0.05 / _actualSpeed).round();
        final elapsedSeconds = (_progress * (_totalChars * 0.05 / _actualSpeed))
            .round();

        setState(() {
          _isLoading = false;
          _totalTime = _formatTime(totalSeconds);
          _currentTime = _formatTime(elapsedSeconds);
          _isPlaying = true;
        });

        if (_isPlaying) {
          _baseIndex = _currentIndex;
          await TtsService.speak(_bookText.substring(_baseIndex));
        }
        return;
      }

      // السلوك العادي
      final text = await TtsService.extractTextFromPdfUrl(pdfUrl);

      if (text.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Could not extract text from PDF.';
        });
        return;
      }

      _bookText = text;
      _totalChars = text.length;
      final totalSeconds = (_totalChars * 0.05 / _actualSpeed).round();
      final elapsedSeconds = (_progress * (_totalChars * 0.05 / _actualSpeed))
          .round();

      setState(() {
        _isLoading = false;
        _totalTime = _formatTime(totalSeconds);
        _currentTime = _formatTime(elapsedSeconds);
      });

      if (widget.autoPlay || _isPlaying) {
        setState(() => _isPlaying = true);
        _baseIndex = _currentIndex;
        final remainingText = _bookText.substring(_baseIndex);
        await TtsService.speak(remainingText);
      }
    } catch (e) {
      TtsService.stop();
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load book: $e';
        _totalChars = 0;
      });
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _togglePlay() async {
    if (_isLoading || _bookText.trim().isEmpty) return;

    if (_isPlaying) {
      await TtsService.pause();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      _baseIndex = _currentIndex;
      final remainingText = _bookText.substring(_baseIndex);
      await TtsService.speak(remainingText);
    }
  }

  Future<void> _changeSpeed() async {
    int currentIndex = _displaySpeeds.indexOf(_displaySpeed);
    int nextIndex = (currentIndex + 1) % _displaySpeeds.length;

    setState(() {
      _displaySpeed = _displaySpeeds[nextIndex];
      _actualSpeed = _actualSpeeds[nextIndex];
    });

    await TtsService.setRate(_actualSpeed);
    context.read<MiniPlayerBloc>().add(UpdateSpeed(_actualSpeed));

    if (_isPlaying) {
      _baseIndex = _currentIndex;
      final remainingText = _bookText.substring(_currentIndex);
      await TtsService.speak(remainingText);
    }
  }

  Future<void> _restart() async {
    _currentIndex = 0;
    _baseIndex = 0;
    setState(() {
      _isPlaying = true;
      _progress = 0.0;
      _currentTime = '00:00';
    });
    await TtsService.speak(_bookText);
  }

  Future<void> _stop() async {
    await TtsService.stop();
    setState(() {
      _isPlaying = false;
      _progress = 0.0;
      _currentTime = '00:00';
    });
  }

  // void _onMinimize() {
  //   // حفظ الحالة الحقيقية (مهم جداً)
  //   context.read<MiniPlayerBloc>().add(
  //     SyncMiniPlayerEvent(
  //       book: widget.book,
  //       isPlaying: _isPlaying, // ← استخدم المتغير الحقيقي
  //       progress: _progress,
  //       speed: _actualSpeed,
  //     ),
  //   );

  //   // إغلاق الشاشة
  //   Navigator.of(context).pop();
  // }
  void _onMinimize() {
    // وقف الـ callbacks الحالية أول
    TtsService.onProgress((_, __, ___) {}); // فاضي عشان مايبعتش updates
    TtsService.onComplete(() {});

    BookPipController.instance.show(
      context: context,
      book: widget.book,
      text: _bookText,
      playing: _isPlaying,
      currentProgress: _progress,
      currentSpeed: _actualSpeed,
      charIndex: _currentIndex,
    );

    Navigator.of(context).pop();
  }

  String _getDisplaySpeed(double speed) {
    if (speed % 1 == 0) {
      return '${speed.toInt()}x';
    }
    return '${speed}x';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar:
          true, // عشان الخلفية تمتد تحت الـ AppBar والـ status bar
      backgroundColor: Colors.transparent,
      appBar: MediaPlayerAppBar(onMinimize: _onMinimize, onMore: () {}),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.10, // عدّل القيمة دي حسب اللي يعجبك (0.0 - 1.0)
              child: Image.asset(
                'assets/images/top_trending.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // طبقة تعتيم إضافية (اختياري لو عايز التباين يبقى أوضح)
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 16.h),

                  // Category badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      widget.book.category ?? 'Novel',
                      style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                    ),
                  ),

                  SizedBox(height: 24.h),

                  BookCoverCard(coverUrl: widget.book.cover),

                  SizedBox(height: 20.h),

                  Text(
                    widget.book.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 6.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person, color: Colors.white54, size: 16),
                      SizedBox(width: 4.w),
                      Text(
                        widget.book.author ?? 'Unknown',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      BlocBuilder<FavoritesBloc, FavoritesState>(
                        builder: (context, state) {
                          final isFavorite = state is FavoritesLoaded
                              ? state.favoriteIds.contains(widget.book.id)
                              : widget.book.isFavorite;

                          widget.book.isFavorite = isFavorite;

                          return IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border,
                              color: isFavorite
                                  ? AppColors.primaryStart
                                  : Colors.white54,
                              size: 26,
                            ),
                            onPressed: () {
                              context.read<FavoritesBloc>().add(
                                ToggleFavorite(widget.book.id),
                              );
                            },
                          );
                        },
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.share_outlined,
                          color: Colors.white54,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  if (_isLoading)
                    const PlayerLoadingView()
                  else if (_errorMessage != null)
                    PlayerErrorView(message: _errorMessage!)
                  else
                    PlayerProgressBar(
                      progress: _progress,
                      currentTime: _currentTime,
                      totalTime: _totalTime,
                      onChangeStart: (_) => _isDragging = true,
                      onChanged: (value) {
                        setState(() {
                          _progress = value;
                          final elapsedSeconds =
                              (value * (_totalChars * 0.05 / _actualSpeed))
                                  .round();
                          _currentTime = _formatTime(elapsedSeconds);
                        });
                      },
                      onChangeEnd: (value) async {
                        _isDragging = false;
                        _baseIndex = (value * _totalChars).toInt();
                        _currentIndex = _baseIndex;
                        setState(() => _progress = value);

                        final remainingText = _bookText.substring(
                          _currentIndex,
                        );
                        await TtsService.speak(remainingText);
                      },
                    ),

                  SizedBox(height: 20.h),

                  PlayerControls(
                    isLoading: _isLoading,
                    isPlaying: _isPlaying,
                    displaySpeedLabel: _getDisplaySpeed(_displaySpeed),
                    onChangeSpeed: _changeSpeed,
                    onRestart: _restart,
                    onTogglePlay: _togglePlay,
                    onStop: _stop,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
