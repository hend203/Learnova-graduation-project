import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';



class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        Text(
          "Welcome Back".tr(),
          style: TextStyle(
            fontSize: width * 0.07,
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          "Sign in to continue your journey".tr(),
          style: TextStyle(fontSize: width * 0.04, color: AppColors.white),
        ),
      ],
    );
  }
}
