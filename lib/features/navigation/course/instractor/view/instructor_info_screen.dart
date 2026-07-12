import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/course/bloc/course_favorites_bloc.dart';
import 'package:learnova/features/navigation/course/course_daetail/course_detail_screen.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';
import 'package:learnova/features/navigation/course/home/widgets/horizontal_course_list.dart';
import 'package:learnova/features/navigation/course/instractor/bloc/instructor_profile_cubit.dart';
import 'package:learnova/features/navigation/course/instractor/models/instructor_profile_model.dart';

class InstructorInfoScreen extends StatefulWidget {
  final String instructorId;

  const InstructorInfoScreen({super.key, required this.instructorId});

  @override
  State<InstructorInfoScreen> createState() => _InstructorInfoScreenState();
}

class _InstructorInfoScreenState extends State<InstructorInfoScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          InstructorProfileCubit()..fetchInstructorProfile(widget.instructorId),
      child: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
        builder: (context, state) {
          if (state is InstructorProfileLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is InstructorProfileError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    ElevatedButton(
                      onPressed: () => context
                          .read<InstructorProfileCubit>()
                          .fetchInstructorProfile(widget.instructorId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is InstructorProfileLoaded) {
            return _InstructorBody(
              profile: state.instructor,
              onFollow: () =>
                  context.read<InstructorProfileCubit>().toggleFollow(),
              instructorId: widget.instructorId,
            );
          }
          return const Scaffold();
        },
      ),
    );
  }
}

class _InstructorBody extends StatelessWidget {
  final InstructorProfileModel profile;
  final VoidCallback onFollow;
  final String instructorId;

  const _InstructorBody({
    required this.profile,
    required this.onFollow,
    required this.instructorId,
  });

  List<CourseModel> _toCourseModels(
    List<InstructorReleaseItem> items,
    String instructorName,
  ) {
    return items
        .map(
          (e) => CourseModel(
            id: e.id,
            title: e.title,
            description: '',
            thumbnail: e.thumbnail,
            rating: e.averageRating,
            studentsCount: 0,
            isFree: false,
            isFeatured: false,
            instructorName: instructorName,
            categoryName: e.categoryName,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final popularCourses = _toCourseModels(
      profile.popularCourses,
      profile.name,
    );
    final latestCourses = _toCourseModels(profile.latestCourses, profile.name);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _InstructorHeader(
            profile: profile,
            onBack: () => Navigator.pop(context),
            onFollow: onFollow,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24.h),

                  _sectionHeader('Popular Courses'),
                  SizedBox(height: 10.h),
                  _PopularCoursesList(courses: popularCourses),

                  SizedBox(height: 32.h),
                  _sectionHeader('Latest Courses'),
                  SizedBox(height: 10.h),
                  HorizontalCourseList(courses: latestCourses),

                  SizedBox(height: 32.h),
                  _sectionHeader('Similar Instructors'),
                  SizedBox(height: 12.h),
                  _SimilarInstructorsList(
                    instructors: profile.similarInstructors,
                  ),

                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            'See All',
            style: TextStyle(color: AppColors.primaryStart, fontSize: 14.sp),
          ),
        ),
      ],
    );
  }
}

// ── Header ──
class _InstructorHeader extends StatelessWidget {
  final InstructorProfileModel profile;
  final VoidCallback onBack;
  final VoidCallback onFollow;

  const _InstructorHeader({
    required this.profile,
    required this.onBack,
    required this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 280.h,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: profile.image,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: Colors.grey[800]),
            errorWidget: (_, __, ___) => Container(color: Colors.grey[800]),
          ),
        ),
        Container(
          height: 280.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.0),
                AppColors.white,
              ],
              stops: const [0.0, 0.35, 0.7, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 45.h,
          left: 16.w,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            onPressed: onBack,
          ),
        ),
        Positioned(
          bottom: 60.h,
          left: 24.w,
          right: 24.w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${profile.monthlyStudents} MONTHLY STUDENTS',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  GestureDetector(
                    onTap: onFollow,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: profile.isFollowed
                            ? AppColors.primaryStart
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: profile.isFollowed
                              ? AppColors.primaryStart
                              : Colors.white,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            profile.isFollowed
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                            size: 16.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '${profile.followersCount}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.share, color: Colors.white, size: 16.sp),
                        SizedBox(width: 6.w),
                        Text(
                          'Share',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Popular Courses مع Favorite ──
class _PopularCoursesList extends StatelessWidget {
  final List<CourseModel> courses;

  const _PopularCoursesList({required this.courses});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseFavoritesBloc, CourseFavoritesState>(
      builder: (context, state) {
        final favoriteIds = state is CourseFavoritesLoaded
            ? state.favoriteIds
            : <String>{};

        return Column(
          children: List.generate(courses.length, (index) {
            final course = courses[index];
            final isFav = favoriteIds.contains(course.id.toString());

            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CourseDetailScreen(course: course),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: CachedNetworkImage(
                        imageUrl: course.thumbnail,
                        width: 60.w,
                        height: 60.h,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AppColors.greyBackground),
                        errorWidget: (_, __, ___) =>
                            Icon(Icons.play_circle, color: AppColors.grey),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            course.instructorName ?? '',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.textPrimary.withOpacity(0.7),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.read<CourseFavoritesBloc>().add(
                        ToggleCourseFavorite(course.id.toString()),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8.r),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav
                              ? AppColors.primaryStart
                              : AppColors.textSecondary,
                          size: 22.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ── Similar Instructors ──
class _SimilarInstructorsList extends StatelessWidget {
  final List<SimilarInstructorItem> instructors;

  const _SimilarInstructorsList({required this.instructors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: instructors.length,
        itemBuilder: (context, index) {
          final instructor = instructors[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InstructorInfoScreen(
                  instructorId: instructor.id.toString(),
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32.r,
                    backgroundImage: NetworkImage(instructor.image),
                    backgroundColor: AppColors.greyBackground,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    instructor.name,
                    style: TextStyle(fontSize: 12.sp),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
