import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/features/setting/presentation/cubit/setting_cubit.dart';
import '../cubit/settings_state.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return Column(
            children: [
              RadioListTile<String>(
                value: 'en',
                groupValue: state.language,
                title: const Text('English'),
                onChanged: (value) async {
                  await context.setLocale(Locale(value!));

                  context.read<SettingsCubit>().changeLanguage(value);
                },
              ),
              RadioListTile<String>(
                value: 'ar',
                groupValue: state.language,
                title: const Text('Arabic'),
                onChanged: (value) async {
                  await context.setLocale(Locale(value!));

                  context.read<SettingsCubit>().changeLanguage(value);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
