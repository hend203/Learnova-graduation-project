import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/auth_services.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/auth/register/presentation/widgets/custom_botton.dart';
import 'package:learnova/features/auth/register/presentation/widgets/email_validation.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/custom_text_field.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/sign_up_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _saveUserToPrefs({
    required String email,
    required String name,
    required String uid,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userEmail', email);
    await prefs.setString('userName', name);
    await prefs.setString('userUID', uid);
  }

  Future<void> _loginWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = await AuthService().loginUser(
        _email.text.trim(),
        _password.text.trim(),
      );

      if (!mounted) return;

      await _saveUserToPrefs(email: user.email, name: user.name, uid: user.id);

      final prefs = await SharedPreferences.getInstance();
      print("TOKEN AFTER LOGIN = ${prefs.getString('token')}");

      await Future.delayed(const Duration(milliseconds: 100));

      final welcomeShown = await PreferencesHelper.isWelcomeShown();

      if (!mounted) return;

      if (!welcomeShown) {
        await PreferencesHelper.setWelcomeShown(true);
        context.go(AppRouter.kWelcomeView);
      } else {
        context.go(AppRouter.kMainView);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Google login not supported yet'.tr()),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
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
            const SizedBox(height: 8),

            EmailValidation(emailController: _email),
            const SizedBox(height: 16),

            CustomTextField(
              icon: Icons.lock_outline,
              label: 'Password'.tr(),
              obscureText: _obscure,
              suffixIcon: _obscure ? Icons.visibility_off : Icons.visibility,
              controller: _password,
              onSuffixTap: () => setState(() => _obscure = !_obscure),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password'.tr();
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters'.tr();
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(AppRouter.kForgotPasswordView),
                child: Text(
                  'Forgot Password?'.tr(),
                  style: TextStyle(
                    color: AppColors.primaryStart,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            CustomBotton(
              title: 'Sign In',
              isLoading: _isLoading,
              onPressed: _loginWithEmail,
            ),

            const SizedBox(height: 16),

            Text('or'.tr(), style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: SignInButton(
                Buttons.Google,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.045),
                ),
                onPressed: _isLoading ? null : _loginWithGoogle,
              ),
            ),

            const SizedBox(height: 16),
            const SignUpText(),
          ],
        ),
      ),
    );
  }
}
