import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/utils/app_router.dart';

class SignUpText extends StatelessWidget {
  const SignUpText({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?".tr(),
          style: TextStyle(
            color: AppColors.black,
          ), 
        ),
        GestureDetector(
          onTap: () {
            GoRouter.of(context).pushReplacement(AppRouter.kRegisterView);
          },
          child: Text(
            "Sign Up".tr(),
            style: TextStyle(
              color: AppColors
                  .primaryStart, // غيري kBorderFocus لـ AppColors.primaryStart
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
