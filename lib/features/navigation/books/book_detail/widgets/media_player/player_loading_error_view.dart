// lib/features/navigation/home/media_player/widgets/player_loading_error_view.dart

import 'package:flutter/material.dart';

class PlayerLoadingView extends StatelessWidget {
  const PlayerLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 8),
          Text('Loading book...', style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }
}

class PlayerErrorView extends StatelessWidget {
  final String message;

  const PlayerErrorView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        message,
        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }
}
