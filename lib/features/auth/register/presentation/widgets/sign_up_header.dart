import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/features/auth/register/presentation/widgets/custom_text.dart';

class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LabelText(label: 'Create Account'.tr()),
        const SizedBox(height: 8),
        SubLabelText(subLabel: 'Create your account to start exploring'.tr()),
      ],
    );
  }
}
