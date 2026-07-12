import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

Widget sectionLabel(String label) {
  return Text(
    label.toUpperCase(),
    style: const TextStyle(
      color: AppColors.textSecondary,
      fontSize: 10,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );
}