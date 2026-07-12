// lib/core/widgets/custom_text_field.dart
import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool obscureText;
  final IconData? suffixIcon;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final VoidCallback? onSuffixTap; // ← الجديد ده!

  const CustomTextField({
    super.key,
    this.icon,
    required this.label,
    this.obscureText = false, // غيرت obscureText لـ obscurePassword عشان أوضح
    this.suffixIcon,
    this.keyboard,
    this.validator,
    this.controller,
    this.onSuffixTap, // ← الجديد
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: obscureText,
      validator: validator,
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        suffixIcon: suffixIcon != null
            ? GestureDetector(
                onTap: onSuffixTap, // ← هنا الـ magic! 🎉
                child: Icon(suffixIcon, color: AppColors.primaryStart),
              )
            : null,
        labelText: label,
        hintText: label,
        labelStyle: TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.textField,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primaryStart,
            width: 1.8,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
      ),
    );
  }
}
