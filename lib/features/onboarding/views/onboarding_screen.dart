import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/onboarding/models/onboarding_model.dart';
import 'package:learnova/features/onboarding/widgets/dots_indicator.dart';
import 'package:learnova/features/onboarding/widgets/onboarding_buttons.dart';
import 'package:learnova/features/onboarding/widgets/onboarding_content.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingModel> _pages = [
    OnboardingModel(
      image: 'assets/images/onboarding1.png',
      title: 'Welcome',
      description: 'Stream any song, anywhere, anytime',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding2.png',
      title: 'Sync with Lyrics',
      description: 'Listen to your music with time-synced lyrics',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding3.png',
      title: 'Join Community',
      description: 'Join the community to add, sync and translate lyrics',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 7,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return OnboardingContent(
                    model: _pages[index],
                    isLastPage: index == _pages.length - 1,
                  );
                },
              ),
            ),

            Container(
              height: 220,
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => DotIndicator(isActive: _currentIndex == index),
                    ),
                  ),

                  const SizedBox(height: 12),

                  GradientButton(
                    text: _currentIndex == _pages.length - 1
                        ? "GET STARTED"
                        : "CONTINUE",
                    onPressed: () async {
                      if (_currentIndex == _pages.length - 1) {
                        await PreferencesHelper.setOnboardingCompleted(true);

                        /// ✅ مهم جدًا عشان يمنع bug
                        await Future.delayed(
                          const Duration(milliseconds: 100),
                        );

                        context.go(AppRouter.kLoginView);
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    isPrimary: true,
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () async {
                      await PreferencesHelper.setOnboardingCompleted(true);

                      await Future.delayed(
                        const Duration(milliseconds: 100),
                      );

                      context.go(AppRouter.kLoginView);
                    },
                    child: const Text(
                      "SKIP",
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}