import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/books/book_reader/widgets/book_inline_chat_sheet.dart';
import 'package:learnova/features/navigation/books/book_reader/widgets/book_summarize_sheet.dart';
import 'package:learnova/features/navigation/chatbot/data/datasources/chat_remote_datasource.dart';
import 'package:learnova/features/navigation/chatbot/data/repositories/chat_repository_impl.dart';
import 'package:learnova/features/navigation/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_cubit.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'reader_action_button.dart';

class ReaderBottomBar extends StatefulWidget {
  final BookModel book;
  final VoidCallback onFavoriteTap;
  final bool isCourse; // ← جديد

  const ReaderBottomBar({
    super.key,
    required this.book,
    required this.onFavoriteTap,
    this.isCourse = false,
  });

  @override
  State<ReaderBottomBar> createState() => _ReaderBottomBarState();
}

class _ReaderBottomBarState extends State<ReaderBottomBar> {
  String? _extractedText;

  Future<String?> _extractPdfText() async {
    if (_extractedText != null) return _extractedText;
    try {
      final pdfUrl = widget.book.pdf;
      if (pdfUrl == null || pdfUrl.isEmpty) return null;

      final response = await http.get(Uri.parse(pdfUrl));
      if (response.statusCode != 200) return null;

      final document = PdfDocument(inputBytes: response.bodyBytes);
      final extractor = PdfTextExtractor(document);
      final text = extractor.extractText();
      document.dispose();

      _extractedText = text.length > 4000 ? text.substring(0, 4000) : text;
      return _extractedText;
    } catch (e) {
      return null;
    }
  }

  void _openSummarize(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final pdfText = await _extractPdfText();
    if (context.mounted) Navigator.of(context).pop();
    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        useRootNavigator: true,
        builder: (_) => BookSummarizeSheet(book: widget.book, pdfText: pdfText),
      );
    }
  }

  void _openChat(BuildContext context) async {
    final pdfText = await _extractPdfText();
    final cubit = ChatCubit(
      sendMessageUseCase: SendMessageUseCase(
        ChatRepositoryImpl(
          remoteDataSource: ChatRemoteDataSourceImpl(client: http.Client()),
        ),
      ),
    );
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: BookInlineChatSheet(book: widget.book, pdfText: pdfText),
      ),
    ).whenComplete(() => cubit.close());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      color: AppColors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ReaderActionButton(
            icon: Icons.chat_outlined,
            label: 'Chat Bot',
            onTap: () => _openChat(context),
          ),
          widget.isCourse
              ? ReaderActionButton(
                  // ← مسار الكورس: مفيش FavoritesBloc بتاع كورسات هنا،
                  // فبنعتمد على widget.book.isFavorite مباشرة (بيتحدّث optimistic من الشاشة الأب)
                  icon: widget.book.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: 'Favorite',
                  color: AppColors.primaryStart,
                  onTap: widget.onFavoriteTap,
                )
              : BlocBuilder<FavoritesBloc, FavoritesState>(
                  builder: (context, state) {
                    final isFavorite = state is FavoritesLoaded
                        ? state.favoriteIds.contains(widget.book.id)
                        : widget.book.isFavorite;
                    widget.book.isFavorite = isFavorite;
                    return ReaderActionButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: 'Favorite',
                      color: AppColors.primaryStart,
                      onTap: widget.onFavoriteTap,
                    );
                  },
                ),
          ReaderActionButton(
            icon: Icons.share_rounded,
            label: 'Share',
            onTap: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Link copied'))),
          ),
          ReaderActionButton(
            icon: Icons.summarize_outlined,
            label: 'Summarize',
            onTap: () => _openSummarize(context),
          ),
        ],
      ),
    );
  }
}
