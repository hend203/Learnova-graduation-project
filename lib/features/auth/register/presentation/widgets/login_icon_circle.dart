import 'package:flutter/material.dart';

class LoginIconCircle extends StatelessWidget {
  const LoginIconCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(64),
        border: Border.all(color: Colors.white.withAlpha(102), width: 2),
      ),
      child: const Icon(Icons.menu_book_sharp, size: 50, color: Colors.white),
    );
  }
}
