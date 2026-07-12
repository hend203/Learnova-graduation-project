import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsState.initial());

  Future<void> loadLanguage() async {
    final lang =
        await PreferencesHelper.getLanguage();

    emit(
      state.copyWith(
        language: lang,
      ),
    );
  }

  Future<void> changeLanguage(
      String lang) async {
    await PreferencesHelper.saveLanguage(
      lang,
    );

    emit(
      state.copyWith(
        language: lang,
      ),
    );
  }


}