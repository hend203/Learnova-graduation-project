import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/di/service_locator.dart';
import 'package:learnova/core/services/profile_service.dart';
import 'package:learnova/features/auth/forgot_password/views/otp_verification_screen.dart';

import 'package:learnova/features/auth/register/views/register_screen.dart';
import 'package:learnova/features/auth/reset_password/views/reset_password_screen.dart';
import 'package:learnova/features/auth/forgot_password/views/forgot_password_screen.dart';
import 'package:learnova/features/auth/sign_in/views/sign_in_screen.dart';

import 'package:learnova/features/navigation/books/presentation/cubits/books_cubit.dart';
import 'package:learnova/features/navigation/books/views/discover_view.dart';
import 'package:learnova/features/navigation/chatbot/presentation/screens/chat_welcome_screen.dart';
import 'package:learnova/features/navigation/chatbot/presentation/widgets/chatbot_injection.dart';
import 'package:learnova/features/navigation/home/home_screen.dart';
import 'package:learnova/features/navigation/home/search/views/search_screen.dart';
import 'package:learnova/features/navigation/main_screen.dart';
import 'package:learnova/features/navigation/profile/models/user_model.dart';
import 'package:learnova/features/navigation/profile/presentation/cubit/edit_profile_cubit.dart';
import 'package:learnova/features/navigation/profile/views/edit_profile_screen.dart';
import 'package:learnova/features/navigation/profile/views/profile_screen.dart';

import 'package:learnova/features/onboarding/views/onboarding_screen.dart';
import 'package:learnova/features/setting/presentation/cubit/setting_cubit.dart';
import 'package:learnova/features/setting/presentation/views/about_screen.dart';
import 'package:learnova/features/setting/presentation/views/help_desk_screen.dart';
import 'package:learnova/features/setting/presentation/views/language_screen.dart';
import 'package:learnova/features/setting/presentation/views/setting_screen.dart';
import 'package:learnova/features/welcome/views/welcome_screen.dart';

abstract class AppRouter {
  static const kOnboardingView = '/';
  static const kLoginView = '/loginView';
  static const kRegisterView = '/registerView';
  static const kResetPasswordView = '/resetPasswordView';
  static const kForgotPasswordView = '/forgotPasswordView';
  static const kOtpVerificationView = '/otpVerificationView'; // ← جديد

  static const kMainView = '/mainView';
  static const kHomeView = '/homeView';
  static const kSearchView = '/searchView';
  static const kWelcomeView = '/welcomeView';
  static const kDiscoverView = '/discoverView';
  static const kProfileView = '/profileView';
  static const kEditProfileView = '/editProfileView';
  static const kSettingsView = '/settingsView';
  static const kLanguageView = '/languageView';
  static const kHelpDeskView = '/helpDeskView';
  static const kAboutView = '/aboutView';
  static const kChatbotView = '/chatbot';

  static GoRouter getRouter(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: kOnboardingView,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: kLoginView,
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: kRegisterView,
          builder: (context, state) => const RegisterScreen(),
        ),

        // ── Forgot / OTP / Reset flow ─────────────────────────
        GoRoute(
          path: kForgotPasswordView,
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: kOtpVerificationView,
          builder: (context, state) {
            final email = state.extra as String;
            return OtpVerificationScreen(email: email);
          },
        ),
        GoRoute(
          path: kResetPasswordView,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return ResetPasswordScreen(
              email: data['email'] as String,
              otp: data['otp'] as String,
            );
          },
        ),

        // ───────────────────────────────────────────────────────
        GoRoute(
          path: kMainView,
          builder: (context, state) => const MainScreen(),
        ),
        GoRoute(path: kHomeView, builder: (context, state) => HomeScreen()),
        GoRoute(
          path: kSearchView,
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: kWelcomeView,
          builder: (context, state) => const WelcomeScreen(),
        ),
        GoRoute(
          path: kDiscoverView,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<BooksCubit>(),
            child: const DiscoverView(),
          ),
        ),
        GoRoute(
          path: kProfileView,
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: kEditProfileView,
          builder: (context, state) {
            final user = state.extra as UserModel;
            return BlocProvider(
              create: (_) => EditProfileCubit(ProfileService()),
              child: EditProfileScreen(user: user),
            );
          },
        ),
        GoRoute(
          path: kSettingsView,
          builder: (context, state) {
            final user = state.extra as UserModel;
            return BlocProvider(
              create: (_) => getIt<SettingsCubit>()..loadLanguage(),
              child: SettingsScreen(user: user),
            );
          },
        ),
        GoRoute(
          path: kLanguageView,
          builder: (context, state) => BlocProvider.value(
            value: getIt<SettingsCubit>(),
            child: const LanguageScreen(),
          ),
        ),
        GoRoute(
          path: kHelpDeskView,
          builder: (context, state) => const HelpDeskScreen(),
        ),
        GoRoute(
          path: kAboutView,
          builder: (context, state) => const AboutScreen(),
        ),
        GoRoute(
          path: kChatbotView,
          builder: (context, state) {
            final lessonId = state.extra as int?;
            return BlocProvider(
              create: (_) => createChatCubit(),
              child: ChatWelcomeScreen(lessonId: lessonId),
            );
          },
        ),
      ],
    );
  }
}
