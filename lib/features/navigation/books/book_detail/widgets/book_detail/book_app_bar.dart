import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookAppBar extends StatelessWidget implements PreferredSizeWidget {
  final BookModel book;
  final VoidCallback onFavoriteTap;

  const BookAppBar({
    super.key,
    required this.book,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, state) {
            final isFavorite = state is FavoritesLoaded
                ? state.favoriteIds.contains(book.id)
                : book.isFavorite;

            book.isFavorite = isFavorite;

            return IconButton(
              padding: const EdgeInsets.only(right: 16),
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: AppColors.primaryStart,
              ),
              onPressed: onFavoriteTap,
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
