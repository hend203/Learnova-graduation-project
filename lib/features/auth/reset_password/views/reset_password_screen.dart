import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/password_reset_service.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/features/auth/register/presentation/widgets/arrow_back.dart';
import 'package:learnova/features/auth/register/presentation/widgets/custom_text.dart';
import 'package:learnova/features/auth/register/presentation/widgets/login_icon_circle.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/custom_text_field.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordResetService = PasswordResetService();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Passwords do not match'),
          backgroundColor: Colors.grey[800],
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _passwordResetService.resetPassword(
        email: widget.email,
        otp: widget.otp,
        password: _newPasswordController.text.trim(),
        passwordConfirmation: _confirmPasswordController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password reset successfully!'),
          backgroundColor: Colors.grey[800],
        ),
      );

      context.go(AppRouter.kLoginView);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.grey[800],
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final horizontalPadding = size.width * 0.07;

    return Scaffold(
      body: Container(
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
          child: Column(
            children: [
              ArrowBack(route: '/loginView'),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      LoginIconCircle(),
                      const SizedBox(height: 40),

                      LabelText(label: 'Reset Password'.tr()),
                      const SizedBox(height: 8),
                      SubLabelText(
                        subLabel: 'Please enter your new password below'.tr(),
                      ),
                      const SizedBox(height: 32),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(26),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              CustomTextField(
                                icon: Icons.lock_outline,
                                label: 'New Password'.tr(),
                                obscureText: _obscureNewPassword,
                                suffixIcon: _obscureNewPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                controller: _newPasswordController,
                                onSuffixTap: () => setState(
                                  () => _obscureNewPassword =
                                      !_obscureNewPassword,
                                ),
                                validator: (v) {
                                  if (v?.isEmpty ?? true) {
                                    return 'Required'.tr();
                                  }
                                  if ((v?.length ?? 0) < 8) {
                                    return 'Min 6 characters'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              CustomTextField(
                                icon: Icons.lock_outline,
                                label: 'Confirm Password'.tr(),
                                obscureText: _obscureConfirmPassword,
                                suffixIcon: _obscureConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                controller: _confirmPasswordController,
                                onSuffixTap: () => setState(
                                  () => _obscureConfirmPassword =
                                      !_obscureConfirmPassword,
                                ),
                                validator: (v) {
                                  if (v != _newPasswordController.text) {
                                    return 'Passwords do not match'.tr();
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 32),

                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _resetPassword,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                    ),
                                    child: _isLoading
                                        ? const CircularProgressIndicator(
                                            color: Colors.white,
                                          )
                                        : Text(
                                            'Reset Password'.tr(),
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
