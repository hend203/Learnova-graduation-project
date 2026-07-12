// lib/features/navigation/home/media_player/widgets/player_progress_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PlayerProgressBar extends StatelessWidget {
  final double progress;
  final String currentTime;
  final String totalTime;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  const PlayerProgressBar({
    super.key,
    required this.progress,
    required this.currentTime,
    required this.totalTime,
    this.onChangeStart,
    required this.onChanged,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            activeTrackColor: Colors.white,
            inactiveTrackColor: Colors.white24,
            thumbColor: Colors.white,
          ),
          child: Slider(
            value: progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0,
            onChangeStart: (v) => onChangeStart?.call(v),
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currentTime,
                style: TextStyle(color: Colors.white54, fontSize: 12.sp),
              ),
              Text(
                totalTime,
                style: TextStyle(color: Colors.white54, fontSize: 12.sp),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
