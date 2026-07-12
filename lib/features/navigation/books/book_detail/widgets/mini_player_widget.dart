import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/services/tts_service.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_bloc.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_event.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_state.dart';
import 'package:learnova/features/navigation/books/book_detail/view/media_player_screen.dart';

class MiniPlayerWidget extends StatelessWidget {
  const MiniPlayerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MiniPlayerBloc, MiniPlayerState>(
      builder: (context, state) {
        if (state is! MiniPlayerVisible || state.currentBook == null) {
          return const SizedBox.shrink();
        }

        final book = state.currentBook!;

        return Dismissible(
          key: ValueKey(book.id ?? book.title),
          direction: DismissDirection.horizontal,
          onDismissed: (_) {
            TtsService.stop();
            context.read<MiniPlayerBloc>().add(HideMiniPlayerEvent());
          },
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MediaPlayerScreen(book: book),
                ),
              );
            },
            child: Container(
              height: 72.h,
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C1E),
                border: Border(top: BorderSide(color: Colors.black12)),
              ),
              child: Row(
                children: [
                  SizedBox(width: 12.w),

                  // Book Cover
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.r),
                    child: CachedNetworkImage(
                      imageUrl: book.cover,
                      width: 52.w,
                      height: 52.h,
                      fit: BoxFit.cover,
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // Title + Chapter
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          book.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          "Chapter 1 • Part 2", // تحسين بسيط
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Replay 30s
                  IconButton(
                    icon: const Icon(
                      Icons.replay_30_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () => TtsService.seekBackward(30),
                  ),

                  // Play / Pause
                  IconButton(
                    icon: Icon(
                      state.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: () {
                      if (state.isPlaying) {
                        TtsService.pause();
                      } else {
                        TtsService.resume();
                      }
                      context.read<MiniPlayerBloc>().add(TogglePlayEvent());
                    },
                  ),

                  SizedBox(width: 8.w),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
