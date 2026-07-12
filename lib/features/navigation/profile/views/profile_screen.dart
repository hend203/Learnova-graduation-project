// lib/features/navigation/profile/presentation/view/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/core/services/profile_service.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/profile/presentation/cubit/profile_cubit.dart';
import 'package:learnova/features/navigation/profile/presentation/cubit/profile_state.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/CourseHistoryView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/FavoriteAuthorsView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/FavoriteBooksView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/FavoriteCoursesView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/FavoriteInstructorsView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/ProfileListView.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/profile_header.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/profile_tabs.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatefulWidget {
  final int initialTab;

  const ProfileScreen({super.key, this.initialTab = 1});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late int _selectedTab;
  // 0 = Books, 1 = Authors, 2 = Courses
  int _favTab = 0;
  int _historyTab = 0;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(ProfileService())..loadProfile(),
      child: Scaffold(
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProfileError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<ProfileCubit>().loadProfile(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is ProfileLoaded) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileHeader(
                      user: state.user,
                      onSettingsTap: () {
                        context.push(
                          AppRouter.kSettingsView,
                          extra: state.user,
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    ProfileTabs(
                      selectedIndex: _selectedTab,
                      onTabSelected: (index) {
                        setState(() => _selectedTab = index);
                      },
                    ),
                    const SizedBox(height: 20),

                    // History
                    // بعد
                    if (_selectedTab == 1) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            _FavSubTab(
                              label: 'Books',
                              selected: _historyTab == 0,
                              onTap: () => setState(() => _historyTab = 0),
                            ),
                            const SizedBox(width: 12),
                            _FavSubTab(
                              label: 'Courses',
                              selected: _historyTab == 1,
                              onTap: () => setState(() => _historyTab = 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_historyTab == 0)
                        ProfileListView(
                          loadData: () => ApiService().getRecentlyPlayed().then(
                            (list) =>
                                list.map((e) => BookModel.fromJson(e)).toList(),
                          ),
                          onDelete: (bookId) async {
                            await ApiService().removeFromHistory(bookId);
                          },
                          emptyMessage: "No listening history yet",
                        ),

                      if (_historyTab == 1) const CourseHistoryView(),
                    ],

                    // Favorites — Books / Authors / Courses
                    if (_selectedTab == 3) ...[
                      // في الـ Favorites section بدّلي الـ Padding بيه
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FavSubTab(
                                label: 'Books',
                                selected: _favTab == 0,
                                onTap: () => setState(() => _favTab = 0),
                              ),
                              const SizedBox(width: 8),
                              _FavSubTab(
                                label: 'Authors',
                                selected: _favTab == 1,
                                onTap: () => setState(() => _favTab = 1),
                              ),
                              const SizedBox(width: 8),
                              _FavSubTab(
                                label: 'Courses',
                                selected: _favTab == 2,
                                onTap: () => setState(() => _favTab = 2),
                              ),
                              const SizedBox(width: 8),
                              _FavSubTab(
                                label: 'Instructors',
                                selected: _favTab == 3,
                                onTap: () => setState(() => _favTab = 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_favTab == 0) const FavoriteBooksView(),
                      if (_favTab == 1) const FavoriteAuthorsView(),
                      if (_favTab == 2) const FavoriteCoursesView(),
                      if (_favTab == 3)
                        const FavoriteInstructorsView(), // ← جديد
                    ],
                  ],
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _FavSubTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FavSubTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).primaryColor
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
