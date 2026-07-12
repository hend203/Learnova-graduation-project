// lib/features/navigation/home/media_player/widgets/player_controls.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PlayerControls extends StatelessWidget {
  final bool isLoading;
  final bool isPlaying;
  final String displaySpeedLabel;
  final VoidCallback onChangeSpeed;
  final VoidCallback onRestart;
  final VoidCallback onTogglePlay;
  final VoidCallback onStop;

  const PlayerControls({
    super.key,
    required this.isLoading,
    required this.isPlaying,
    required this.displaySpeedLabel,
    required this.onChangeSpeed,
    required this.onRestart,
    required this.onTogglePlay,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: isLoading ? null : onChangeSpeed,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white54),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              displaySpeedLabel,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        IconButton(
          icon: const Icon(Icons.replay, color: Colors.white, size: 32),
          onPressed: isLoading ? null : onRestart,
        ),

        GestureDetector(
          onTap: isLoading ? null : onTogglePlay,
          child: Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: isLoading ? Colors.white24 : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.black,
              size: 34.sp,
            ),
          ),
        ),

        IconButton(
          icon: const Icon(Icons.stop_rounded, color: Colors.white, size: 32),
          onPressed: isLoading ? null : onStop,
        ),

        const Icon(Icons.nightlight_round, color: Colors.white54, size: 26),
      ],
    );
  }
}
