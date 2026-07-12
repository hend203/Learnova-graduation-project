// lib/features/navigation/books/book_detail/widgets/chapters_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart';
import 'package:learnova/features/navigation/books/book_detail/view/media_player_screen.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_bloc.dart';
import 'package:learnova/features/navigation/books/book_detail/bloc/mini_player_event.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class ChaptersList extends StatelessWidget {
  const ChaptersList({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final chapters = book.chapters ?? [];

    if (chapters.isEmpty) {
      return const Center(child: Text('No chapters available'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: chapters.length,
      itemBuilder: (context, index) {
        final chapter = chapters[index];

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.play_circle_fill_rounded,
            color: AppColors.primaryStart,
            size: 36.sp,
          ),
          title: Text(
            chapter.title,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${(chapter.durationSeconds ?? 0) ~/ 60} minutes',
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          trailing: Text(
            'Listen',
            style: TextStyle(
              color: AppColors.primaryStart,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () async {
            await ApiService().logListen(book.id);

            context.read<MiniPlayerBloc>().add(StartBookEvent(book));

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaPlayerScreen(book: book, autoPlay: true),
              ),
            );
          },
        );
      },
    );
  }
}
