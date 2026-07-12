import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';

class BookSummarizeSheet extends StatefulWidget {
  final BookModel book;
  final String? pdfText;

  const BookSummarizeSheet({super.key, required this.book, this.pdfText});

  @override
  State<BookSummarizeSheet> createState() => _BookSummarizeSheetState();
}

class _BookSummarizeSheetState extends State<BookSummarizeSheet> {
  String _type = 'short';
  String? _summary;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _summary = null;
    });
    try {
      final token = await PreferencesHelper.getToken();

      // لو في isbn → استخدمي /ai/summarise
      // لو مفيش → fallback لـ /books/{id}/summarise
      final String url;
      final Map<String, dynamic> body;

      if (widget.book.isbn != null && widget.book.isbn!.isNotEmpty) {
        url = '${AppConstants.baseUrl}/ai/summarise';
        body = {
          'isbn': widget.book.isbn,
          'summary_type': _type,
          'pdf_text': widget.pdfText,
        };
      } else {
        url = '${AppConstants.baseUrl}/books/${widget.book.id}/summarise';
        body = {'type': _type, 'pdf_text': widget.pdfText};
      }

      final dio = Dio();
      final res = await dio.post(
        url,
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (res.statusCode == 200) {
        // /ai/summarise بترجع data.summary
        // /books/{id}/summarise بترجع summary مباشرة
        final data = res.data;
        setState(
          () => _summary =
              data['data']?['summary'] ??
              data['summary'] ??
              'No summary available.',
        );
      } else {
        setState(() => _error = 'Failed (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.myGradient,
                ),
                child: const Icon(
                  Icons.summarize_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Summary',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ftext,
                      ),
                    ),
                    Text(
                      widget.book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Type Toggle
          Row(
            children: [
              _typeChip('short', 'Short'),
              const SizedBox(width: 8),
              _typeChip('detailed', 'Detailed'),
            ],
          ),

          const SizedBox(height: 16),

          // Content
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text(
                          'Generating summary...',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _fetchSummary,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : // بعد
                  SingleChildScrollView(
                    child: MarkdownBody(
                      data: _summary ?? '',
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.ftext,
                          height: 1.6,
                        ),
                        strong: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.ftext,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                        listBullet: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.ftext,
                        ),
                        blockSpacing: 8,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String value, String label) {
    final selected = _type == value;
    return GestureDetector(
      onTap: () {
        if (_type != value) {
          setState(() => _type = value);
          _fetchSummary();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: selected ? AppColors.myGradient : null,
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xFFDDDDDD),
          ),
          color: selected ? null : Colors.white,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
