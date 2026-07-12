import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/sign_in_form.dart';
import 'package:learnova/features/auth/register/presentation/widgets/login_icon_circle.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/sign_in_header.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryStart.withAlpha(242),
                AppColors.primaryEnd.withAlpha(230),
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: size.width * 0.07,
                vertical: size.height * 0.03,
              ),
              child: Column(
                children: const [
                  SizedBox(height:70),
                  LoginIconCircle(),
                  SizedBox(height: 24),
                  LoginHeader(),
                  SizedBox(height: 10,),
                  SignInForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
