import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SubLabelText extends StatelessWidget {
  final String? subLabel;
  const SubLabelText({super.key, required this.subLabel});

  @override
  Widget build(BuildContext context) {
    return Text(
      subLabel!.tr(),
      style: TextStyle(fontSize: 16, color: Colors.white.withAlpha(217)),
    );
  }
}

class LabelText extends StatelessWidget {
  final String? label;
  const LabelText({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label!.tr(),
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}
