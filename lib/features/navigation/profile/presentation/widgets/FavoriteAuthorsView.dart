import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/auther/view/author_info_screen.dart';

class FavoriteAuthorsView extends StatefulWidget {
  const FavoriteAuthorsView({super.key});

  @override
  State<FavoriteAuthorsView> createState() => _FavoriteAuthorsViewState();
}

class _FavoriteAuthorsViewState extends State<FavoriteAuthorsView> {
  List<Map<String, dynamic>> authors = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteAuthors();
  }

  Future<void> _loadFavoriteAuthors() async {
    try {
      // GET /api/favorites/author
      final data = await ApiService().getFavoriteAuthors();
      setState(() {
        authors = data.map((e) => e as Map<String, dynamic>).toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _removeAuthor(int authorId) async {
    try {
      await ApiService().toggleAuthorFavorite(authorId.toString());
      setState(() {
        authors.removeWhere((a) => a['id'] == authorId);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to remove author')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (authors.isEmpty) {
      return const Center(
        child: Text(
          'No favorite authors yet',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // ✅ نفس شكل SimilarArtist - دوائر في grid
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),

        itemCount: authors.length,
        itemBuilder: (context, index) {
          final author = authors[index];
          final authorId = author['id'] as int;
          final name = author['name'] as String? ?? '';
          final image = author['image'] as String? ?? '';

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AuthorInfoScreen(authorId: authorId.toString()),
                ),
              );
            },
            onLongPress: () {
              // long press لإزالة من المفضلة
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Remove Author'),
                  content: Text('Remove "$name" from favorites?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _removeAuthor(authorId);
                      },
                      child: const Text(
                        'Remove',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        backgroundColor: AppColors.primaryStart.withOpacity(
                          0.15,
                        ),
                        backgroundImage: image.isNotEmpty
                            ? NetworkImage(image)
                            : null,
                        child: image.isEmpty
                            ? Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  color: AppColors.primaryStart,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(3.r),
                          decoration: BoxDecoration(
                            color: AppColors.primaryStart,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 10.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16.sp,
                    color: AppColors.textSecondary,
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
