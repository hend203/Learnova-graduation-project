import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/welcome/blocs/topics_bloc.dart';
import 'package:learnova/features/welcome/widgets/custom_search_bar.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TopicsBloc(),
      child: const _WelcomeScreenView(),
    );
  }
}

class _WelcomeScreenView extends StatefulWidget {
  const _WelcomeScreenView();

  @override
  State<_WelcomeScreenView> createState() => _WelcomeScreenViewState();
}

class _WelcomeScreenViewState extends State<_WelcomeScreenView> {
  late final TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    Future.microtask(() {
      context.read<TopicsBloc>().add(FetchTopics());
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to Learnova',
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Pick more topics',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Search
            CustomSearchBar(searchController: searchController),
            SizedBox(height: 24.h),

            Expanded(
              child: BlocBuilder<TopicsBloc, TopicsState>(
                builder: (context, state) {
                  if (state is TopicsLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: AppColors.primaryStart,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'Loading topics...',
                            style: TextStyle(fontSize: 16.sp),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is TopicsError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 60.sp,
                            color: Colors.red,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            state.message,
                            style: TextStyle(fontSize: 18.sp),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<TopicsBloc>().add(FetchTopics()),
                            child: Text(
                              'Try Again',
                              style: TextStyle(color: AppColors.primaryStart),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is TopicsLoaded) {
                    final topicsToShow = state.filteredTopics.isNotEmpty
                        ? state.filteredTopics
                        : state.topics;

                    if (topicsToShow.isEmpty) {
                      return Center(
                        child: Text(
                          'No topics found',
                          style: TextStyle(fontSize: 18.sp),
                        ),
                      );
                    }

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: topicsToShow.length,
                        itemBuilder: (context, index) {
                          final topic = topicsToShow[index];
                          final isSelected = state.selectedTopics.contains(
                            topic['name'],
                          );

                          return GestureDetector(
                            onTap: () {
                              context.read<TopicsBloc>().add(
                                ToggleTopic(topic['name']!),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryStart
                                      : Colors.transparent,
                                  width: 2.5.w,
                                ),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: Image.network(
                                      topic['image']!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                                color: Colors.grey[200],
                                                child: Center(
                                                  child: Icon(
                                                    Icons.book,
                                                    size: 40.sp,
                                                    color: Colors.grey[500],
                                                  ),
                                                ),
                                              ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        color: AppColors.primaryStart.withAlpha(
                                          100,
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    bottom: 10.h,
                                    left: 0,
                                    right: 0,
                                    child: Text(
                                      topic['name']!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withAlpha(230),
                                            blurRadius: 6,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      top: 8.h,
                                      right: 8.w,
                                      child: Container(
                                        padding: EdgeInsets.all(4.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryStart,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5.w,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 14.sp,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Center(
                child: BlocBuilder<TopicsBloc, TopicsState>(
                  builder: (context, state) {
                    final isActive =
                        state is TopicsLoaded &&
                        state.selectedTopics.length >= 3;

                    return SizedBox(
                      width: 160.w,
                      height: 44.h,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: isActive
                              ? AppColors.primaryGradient
                              : LinearGradient(
                                  colors: [
                                    Colors.grey[400]!,
                                    Colors.grey[600]!,
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: ElevatedButton(
                          onPressed: isActive
                              ? () async {
                                  final currentState = state;

                                  // نجيب الـ IDs الحقيقية بتاعة الـ topics المختارة
                                  final selectedIds = currentState.topics
                                      .where(
                                        (t) => currentState.selectedTopics
                                            .contains(t['name']),
                                      )
                                      .map<int>((t) => t['id'] as int)
                                      .toList();

                                  try {
                                    await ApiService().saveTopics(selectedIds);
                                  } catch (e) {
                                    debugPrint(
                                      'Failed to save topics to server: $e',
                                    );
                                    // اختياري: تقدري تعرضي SnackBar بسيط هنا بدل ما توقفي اليوزر
                                  }

                                  await PreferencesHelper.saveSelectedTopics(
                                    currentState.selectedTopics,
                                  );
                                  await PreferencesHelper.setWelcomeShown(true);

                                  context.go(AppRouter.kMainView);
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
