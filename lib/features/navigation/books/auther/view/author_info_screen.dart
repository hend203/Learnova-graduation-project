import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/auther/models/author_profile_model.dart';
import 'package:learnova/features/navigation/books/book_detail/models/similar_artist_model .dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_detail_screen.dart';
import 'package:learnova/features/navigation/books/book_detail/widgets/book_info/similar_artist.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:learnova/features/navigation/home/widgets/horizontal_book_list.dart';

class AuthorInfoScreen extends StatefulWidget {
  final String authorId;

  const AuthorInfoScreen({super.key, required this.authorId});

  @override
  State<AuthorInfoScreen> createState() => _AuthorInfoScreenState();
}

class _AuthorInfoScreenState extends State<AuthorInfoScreen> {
  AuthorProfileModel? _profile;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final api = ApiService();
      final Map<String, dynamic> data = await api.getAuthorProfile(
        widget.authorId,
      );
      setState(() {
        _profile = AuthorProfileModel.fromJson(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    if (_profile == null) return;
    try {
      final api = ApiService();
      await api.toggleAuthorFavorite(_profile!.id.toString());
      setState(() {
        final nowFollowed = !_profile!.isFollowed;
        _profile = _profile!.copyWith(
          isFollowed: nowFollowed,
          followersCount: nowFollowed
              ? _profile!.followersCount + 1
              : _profile!.followersCount - 1,
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('فشل في عملية المتابعة')));
    }
  }

  List<BookModel> _toBookModels(List<AuthorReleaseItem> items) {
    return items
        .map(
          (e) => BookModel(
            id: e.id.toString(),
            title: e.title,
            author: e.authorName,
            cover: e.coverImage,
            category: e.categoryName,
            rating: e.averageRating,
            pdf: e.pdf,
            authorId: 0,
          ),
        )
        .toList();
  }

  List<SimilarArtistModel> _toSimilarArtists(List<SimilarAuthorItem> items) {
    return items
        .map(
          (e) => SimilarArtistModel(
            id: e.id,
            name: e.name,
            image: e.image,
            role: e.role,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('حدث خطأ', style: TextStyle(fontSize: 16.sp)),
                  SizedBox(height: 8.h),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _error = null;
                      });
                      _loadProfile();
                    },
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final p = _profile!;

    return Column(
      children: [
        _AuthorHeader(
          profile: p,
          onBack: () => Navigator.pop(context),
          onFollow: _toggleFollow,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24.h),

                _sectionHeader('Popular Release', onSeeAll: () {}),
                SizedBox(height: 10.h),
                // ✅ بنمرر الـ books مع FavoritesBloc
                _PopularReleaseList(books: _toBookModels(p.popularReleases)),

                SizedBox(height: 32.h),
                _sectionHeader('Latest Release', onSeeAll: () {}),
                SizedBox(height: 10.h),
                HorizontalBookList(books: _toBookModels(p.latestReleases)),

                SizedBox(height: 32.h),
                _sectionHeader('Similar Artist', onSeeAll: () {}),
                SizedBox(height: 12.h),
                SimilarArtist(
                  similarAuthors: _toSimilarArtists(p.similarArtists),
                  onArtistTap: (artist) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AuthorInfoScreen(authorId: artist.id.toString()),
                      ),
                    );
                  },
                ),

                SizedBox(height: 100.h),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onSeeAll}) {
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
          onPressed: onSeeAll,
          child: Text(
            'See All',
            style: TextStyle(color: AppColors.primaryStart, fontSize: 14.sp),
          ),
        ),
      ],
    );
  }
}

// ── Header ثابت ──
class _AuthorHeader extends StatelessWidget {
  final AuthorProfileModel profile;
  final VoidCallback onBack;
  final VoidCallback onFollow;

  const _AuthorHeader({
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
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${profile.monthlyListeners} MONTHLY LISTENERS',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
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
                  GestureDetector(
                    onTap: () {},
                    child: Container(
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

// ── Popular Release مع favorite icon من الـ Bloc ──
class _PopularReleaseList extends StatelessWidget {
  final List<BookModel> books;
  const _PopularReleaseList({required this.books});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) {
        // نجيب الـ favoriteIds من الـ state لو loaded
        final favoriteIds = state is FavoritesLoaded
            ? state.favoriteIds
            : <String>{};

        return Column(
          children: List.generate(books.length, (index) {
            final book = books[index];
            final isFav = favoriteIds.contains(book.id);

            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(book: book),
                    ),
                  );
                },
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: CachedNetworkImage(
                        imageUrl: book.cover,
                        width: 60.w,
                        height: 60.h,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AppColors.greyBackground),
                        errorWidget: (_, __, ___) =>
                            Icon(Icons.book, color: AppColors.grey),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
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
                            book.author ?? 'Author Unknown',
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
                    // ✅ زر المفضلة من الـ Bloc
                    GestureDetector(
                      onTap: () {
                        context.read<FavoritesBloc>().add(
                          ToggleFavorite(book.id),
                        );
                      },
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
