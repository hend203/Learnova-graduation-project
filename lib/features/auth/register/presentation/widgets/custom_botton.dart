import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

class CustomBotton extends StatelessWidget {
  final GlobalKey<FormState>? formKey;
  final String title;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? borderRadius;
  final double? fontSize;

  const CustomBotton({
    super.key,
    required this.title,
    this.formKey,
    this.onPressed,
    this.isLoading = false,
    this.borderRadius,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () {
                if (formKey != null &&
                    formKey!.currentState != null &&
                    !formKey!.currentState!.validate()) {
                  return;
                }
                onPressed?.call();
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryStart,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              borderRadius ?? size.width * 0.03,
            ),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                title.tr(),
                style: TextStyle(
                  fontSize: fontSize ?? size.width * 0.045,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
