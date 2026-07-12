import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

class DotIndicator extends StatelessWidget {
  final bool isActive;

  const DotIndicator({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryStart : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );
  }
}
