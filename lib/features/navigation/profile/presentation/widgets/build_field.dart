import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

Widget buildField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  String? hint,
  Widget? suffix,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.greyBackground,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: TextField(
      controller: controller,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryStart),
        suffixIcon: suffix,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.all(16),
      ),
    ),
  );
}