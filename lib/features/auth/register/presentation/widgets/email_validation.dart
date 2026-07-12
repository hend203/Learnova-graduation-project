import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/features/auth/sign_in/presentation/widgets/custom_text_field.dart';

class EmailValidation extends StatelessWidget {
  const EmailValidation({
    super.key,
    required TextEditingController emailController,
  }) : _emailController = emailController;

  final TextEditingController _emailController;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      icon: Icons.email_outlined,
      label: 'Email Address'.tr(),
      keyboard: TextInputType.emailAddress,
      controller: _emailController,
      validator: (v) {
        if (v?.trim().isEmpty ?? true) {
          return 'Required'.tr();
        }
        if (!v!.contains('@') || !v.contains('.')) {
          return 'Invalid email'.tr();
        }
        return null;
      },
    );
  }
}
