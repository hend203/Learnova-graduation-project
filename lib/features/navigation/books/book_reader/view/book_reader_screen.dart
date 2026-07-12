import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/services/api_service.dart'; // ← جديد
import 'package:learnova/features/navigation/books/book_reader/widgets/reader_app_bar.dart';
import 'package:learnova/features/navigation/books/book_reader/widgets/reader_bottom_bar.dart';
import 'package:learnova/features/navigation/books/book_reader/widgets/reader_slider.dart';
import 'package:learnova/features/navigation/home/bloc/favorite/favorites_bloc.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class BookReaderScreen extends StatefulWidget {
  final BookModel book;
  final bool isCourse; // ← جديد: true لو المصدر كورس مش كتاب
  final String? courseId; // ← جديد: id الكورس الحقيقي لو مختلف عن book.id

  const BookReaderScreen({
    super.key,
    required this.book,
    this.isCourse = false,
    this.courseId,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();

  int _currentPage = 1;
  int _totalPages = 1;
  double _currentZoom = 1.0;
  bool _isVisible = true;
  String? _extractedText;

  @override
  void initState() {
    super.initState();

    _pdfViewerController.addListener(() {
      if (_pdfViewerController.pageCount > 0) {
        setState(() {
          _totalPages = _pdfViewerController.pageCount;
        });
      }
    });
  }

  void _changeZoom(double delta) {
    double newZoom = (_currentZoom + delta).clamp(0.5, 4.0);
    setState(() => _currentZoom = newZoom);
    _pdfViewerController.zoomLevel = newZoom;
  }

  void _zoomIn() => _changeZoom(0.25);
  void _zoomOut() => _changeZoom(-0.25);
  void _resetZoom() => setState(() {
    _currentZoom = 1.0;
    _pdfViewerController.zoomLevel = 1.0;
  });

  void _toggleUI() {
    setState(() => _isVisible = !_isVisible);
  }

  void _toggleFavorite() {
    if (widget.isCourse) {
      // مسار الكورسات: optimistic update محلي + نداء API الكورس
      setState(() => widget.book.isFavorite = !widget.book.isFavorite);
      final id = widget.courseId ?? widget.book.id;
      ApiService().toggleCourseFavorite(id);
    } else {
      context.read<FavoritesBloc>().add(ToggleFavorite(widget.book.id));
    }
  }

  void _onPageSliderChanged(double value) {
    final pageNumber = value.toInt();
    if (pageNumber >= 1 && pageNumber <= _totalPages) {
      _pdfViewerController.jumpToPage(pageNumber);
      setState(() => _currentPage = pageNumber);
    }
  }

  Future<String?> extractPdfText() async {
    if (_extractedText != null) return _extractedText;
    try {
      final pdfUrl = widget.book.pdf;
      if (pdfUrl == null || pdfUrl.isEmpty) return null;

      final dio = Dio();
      final response = await dio.get<List<int>>(
        pdfUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200 || response.data == null) return null;

      final document = PdfDocument(inputBytes: response.data!);
      final extractor = PdfTextExtractor(document);
      final text = extractor.extractText();
      document.dispose();

      _extractedText = text.length > 4000 ? text.substring(0, 4000) : text;
      return _extractedText;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pdfUrl = widget.book.pdf;

    return Scaffold(
      backgroundColor: AppColors.white,
      extendBodyBehindAppBar: true,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ReaderAppBar(
          isVisible: _isVisible,
          title: widget.book.title,
          zoom: _currentZoom,
          onZoomIn: _zoomIn,
          onZoomOut: _zoomOut,
          onResetZoom: _resetZoom,
        ),
      ),

      body: Stack(
        children: [
          pdfUrl == null || pdfUrl.isEmpty
              ? const Center(
                  child: Text(
                    'No PDF available',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : SfPdfViewer.network(
                  pdfUrl,
                  controller: _pdfViewerController,
                  canShowPaginationDialog: false,
                  enableDoubleTapZooming: true,
                  scrollDirection: PdfScrollDirection.vertical,
                  pageLayoutMode: PdfPageLayoutMode.continuous,
                  pageSpacing: 4,
                  initialZoomLevel: 1.0,
                  onPageChanged: (details) {
                    setState(() {
                      _currentPage = details.newPageNumber;
                    });
                  },
                ),

          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _toggleUI,
            child: const SizedBox.expand(),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              offset: _isVisible ? Offset.zero : const Offset(0, 1),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _isVisible ? 1 : 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReaderSlider(
                      currentPage: _currentPage,
                      totalPages: _totalPages,
                      onChanged: _onPageSliderChanged,
                    ),
                    ReaderBottomBar(
                      book: widget.book,
                      isCourse: widget.isCourse, // ← جديد
                      onFavoriteTap: _toggleFavorite,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pdfViewerController.dispose();
    super.dispose();
  }
}
