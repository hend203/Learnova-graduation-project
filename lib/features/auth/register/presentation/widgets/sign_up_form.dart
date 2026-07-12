import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/auth_services.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/features/auth/register/presentation/widgets/custom_botton.dart';
import 'package:learnova/features/auth/register/presentation/widgets/email_validation.dart';
import 'package:learnova/features/auth/register/presentation/widgets/sign_in_text.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/custom_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();

  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _birthdate = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  String? _selectedGender;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _birthdate.dispose();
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

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _birthdate.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  Future<void> _signUpWithEmail() async {
    if (_loading) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select gender'.tr()),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final user = await AuthService().registerUser(
        name: _fullName.text.trim(),
        email: _email.text.trim(),
        password: _password.text.trim(),
        phone: _phone.text.trim(),
        gender: _selectedGender!,
        birthdate: _selectedDate != null
            ? "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}"
            : '',
      );

      if (!mounted) return;

      await _saveUserToPrefs(
        email: user.email,
        name: user.name,
        uid: user.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created successfully!'.tr()),
          backgroundColor: Colors.green,
        ),
      );

      context.go(AppRouter.kLoginView);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signUpWithGoogle() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Google signup not supported yet'.tr()),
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
            CustomTextField(
              icon: Icons.person_outline,
              label: 'Full Name'.tr(),
              controller: _fullName,
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Required'.tr() : null,
            ),
            const SizedBox(height: 16),

            EmailValidation(emailController: _email),
            const SizedBox(height: 16),

            CustomTextField(
              icon: Icons.phone_outlined,
              label: 'Phone'.tr(),
              controller: _phone,
              keyboard: TextInputType.phone,
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Required'.tr() : null,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              icon: Icons.lock_outline,
              label: 'Password'.tr(),
              obscureText: _obscurePassword,
              suffixIcon:
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
              controller: _password,
              onSuffixTap: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required'.tr();
                if (v.length < 6) return 'Min 6 characters'.tr();
                return null;
              },
            ),
            const SizedBox(height: 16),

            CustomTextField(
              icon: Icons.lock_outline,
              label: 'Confirm Password'.tr(),
              obscureText: _obscureConfirm,
              suffixIcon:
                  _obscureConfirm ? Icons.visibility_off : Icons.visibility,
              controller: _confirmPassword,
              onSuffixTap: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required'.tr();
                if (v != _password.text) return 'Passwords do not match'.tr();
                return null;
              },
            ),
            const SizedBox(height: 16),

            GestureDetector(
              onTap: _selectDate,
              child: AbsorbPointer(
                child: CustomTextField(
                  icon: Icons.calendar_today,
                  label: 'Birthdate'.tr(),
                  controller: _birthdate,
                  validator: (v) =>
                      (v?.isEmpty ?? true) ? 'Required'.tr() : null,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gender'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: Text('Male'.tr()),
                          value: 'male',
                          groupValue: _selectedGender,
                          activeColor: AppColors.primaryStart,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (v) => setState(() => _selectedGender = v),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: Text('Female'.tr()),
                          value: 'female',
                          groupValue: _selectedGender,
                          activeColor: AppColors.primaryStart,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (v) => setState(() => _selectedGender = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            CustomBotton(
              formKey: _formKey,
              title: 'Create Account',
              isLoading: _loading,
              onPressed: _signUpWithEmail,
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: SignInButton(
                Buttons.Google,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.045),
                ),
                onPressed: _signUpWithGoogle,
              ),
            ),

            const SizedBox(height: 16),
            const SignInText(),
          ],
        ),
      ),
    );
  }
}