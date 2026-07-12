import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/di/service_locator.dart';
import 'package:learnova/my_app.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  setupServiceLocator();

  final prefs = await SharedPreferences.getInstance();

  final onboardingCompleted = await PreferencesHelper.isOnboardingCompleted();

  final welcomeShown = await PreferencesHelper.isWelcomeShown();

  final token = prefs.getString('token');

  String initialRoute;

  if (!onboardingCompleted) {
    initialRoute = AppRouter.kOnboardingView;
  } else if (token == null) {
    initialRoute = AppRouter.kLoginView;
  } else if (!welcomeShown) {
    initialRoute = AppRouter.kWelcomeView;
  } else {
    initialRoute = AppRouter.kMainView;
  }
  // if (!onboardingCompleted) {
  //   initialRoute = AppRouter.kOnboardingView;
  // } else if (token == null) {
  //   initialRoute = AppRouter.kLoginView;
  // } else {
  //   initialRoute = AppRouter.kWelcomeView;
  // }
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MyApp(initialRoute: initialRoute),
    ),
  );
}
