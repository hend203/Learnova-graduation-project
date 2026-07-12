import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/discover/views/course_discover_screen.dart';
import 'package:learnova/features/navigation/course/home/views/course_screen.dart';
import 'package:learnova/features/navigation/discover/views/discover_screen.dart';
import 'package:learnova/features/navigation/home/home_screen.dart';
import 'package:learnova/features/navigation/home/widgets/ai_chat_button.dart';
import 'package:learnova/features/navigation/presentation/widgets/animated_bottom_nav.dart';
import 'package:learnova/features/navigation/profile/views/profile_screen.dart';
import 'package:learnova/features/welcome/blocs/topics_bloc.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  Widget? _overlayPage;

  late final List<Widget> _pages = [
    const HomeScreen(),
    const DiscoverScreen(),
    const CourseHomeScreen(),
    const CourseDiscoverScreen(), // Library
    const ProfileScreen(), // Profile
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _overlayPage = null; // ← قفل أي overlay لما تضغطي tab
    });
  }

  // ← دالة تفتح صفحة جوه نفس الـ Scaffold
  void openOverlay(Widget page) {
    setState(() => _overlayPage = page);
  }

  // ← دالة ترجع للتاب الأساسي
  void closeOverlay() {
    setState(() => _overlayPage = null);
  }

  void goToProfileTab(int profileTabIndex) {
    setState(() {
      _selectedIndex = 4; // ← index البروفايل في الـ _pages
      _overlayPage = ProfileScreen(initialTab: profileTabIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TopicsBloc()..add(FetchTopics()),
      child: Scaffold(
        body: SafeArea(child: _overlayPage ?? _pages[_selectedIndex]),

        floatingActionButton: const AIFloatingActionButton(),

        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // BlocBuilder<MiniPlayerBloc, MiniPlayerState>(
            //   builder: (context, state) {
            //     if (state is! MiniPlayerVisible) {
            //       return const SizedBox.shrink();
            //     }
            //     return const MiniPlayerWidget();
            //   },
            // ),
            AnimatedBottomNav(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              barColor: Colors.white,
              shadowColor: const Color(0x1A000000),
              bubbleGradient: AppColors.primaryGradient,
              bubbleShadowColor: Colors.transparent,
              selectedIconColor: Colors.white,
              unselectedIconColor: const Color(0xFFB9BCC5),
              labelColor: const Color(0xFFFF5C7A),
            ),
          ],
        ),
      ),
    );
  }
}
