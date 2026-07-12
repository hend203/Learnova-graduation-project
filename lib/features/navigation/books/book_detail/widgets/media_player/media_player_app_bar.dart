// lib/features/navigation/home/media_player/widgets/media_player_app_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MediaPlayerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onMinimize;
  final VoidCallback onMore;

  const MediaPlayerAppBar({
    super.key,
    required this.onMinimize,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation:
          0, // يمنع ظهور أي ظل لما الصفحة تتعمل لها سكرول تحته
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: IconButton(
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: Colors.white,
          size: 30,
        ),
        onPressed: onMinimize,
      ),
      title: Text(
        'Media Player',
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: onMore,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
