import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

Widget genderChip({
  required String label,
  required IconData icon,
  required String value,
  required String gender,
  required VoidCallback onTap,
}) {
  final isSelected = gender == value;

  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryStart.withOpacity(0.08)
              : AppColors.greyBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryStart
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isSelected
                    ? AppColors.primaryStart
                    : AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(label),
          ],
        ),
      ),
    ),
  );
}