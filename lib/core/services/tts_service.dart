import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';

class TtsService {
  static final FlutterTts _tts = FlutterTts();

  static bool _isInitialized = false;

  static String _currentText = '';

  static int _currentPosition = 0;
  static bool _isSpeaking = false;
  static bool get isSpeaking => _isSpeaking;
  static int get currentPosition => _currentPosition;
  static String get currentText => _currentText;
  static Future<void> _init() async {
    if (_isInitialized) return;
    await _tts.setLanguage("en-US");

    await _tts.setPitch(1.0);

    await _tts.setSpeechRate(0.45);

    await _tts.awaitSpeakCompletion(true);

    await _tts.setQueueMode(1);

    _isInitialized = true;
  }

  // استخراج النص من الـ PDF
  static Future<String> extractTextFromPdfUrl(String pdfUrl) async {
    try {
      final response = await http.get(Uri.parse(pdfUrl));

      if (response.statusCode != 200) {
        throw Exception('Failed to load PDF: ${response.statusCode}');
      }

      final Uint8List bytes = response.bodyBytes;

      final PdfDocument document = PdfDocument(inputBytes: bytes);

      final PdfTextExtractor extractor = PdfTextExtractor(document);

      String text = extractor.extractText();

      document.dispose();

      // تنظيف النص
      text = text
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll('\n', ' ')
          .replaceAll('\r', ' ')
          .trim();

      return text;
    } catch (e) {
      throw Exception('Error extracting PDF text: $e');
    }
  }

  static Future<void> speak(String text, {int startFrom = 0}) async {
    await _init();
    _currentText = text;
    _currentPosition = startFrom;
    _isSpeaking = true;
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 200));
    final remaining = text.substring(startFrom);
    final safeText = remaining.length > 3000
        ? remaining.substring(0, 3000)
        : remaining;
    await _tts.speak(safeText);
  }

  static Future<void> seekTo(double progress) async {
    if (_currentText.isEmpty) return;

    final startIndex = (_currentText.length * progress).toInt();

    final remainingText = _currentText.substring(startIndex);

    await Future.delayed(const Duration(milliseconds: 150));

    await _tts.speak(remainingText);
  }

  static Future<void> stop() async {
    _currentPosition = 0;
    _isSpeaking = false;
    await _tts.stop();
  }

  static Future<void> pause() async {
    _isSpeaking = false;
    await _tts.pause();
  }

  static Future<void> init() async {
    await _init();
  }

  static Future<void> resume() async {
    if (_currentText.isNotEmpty) {
      await speak(_currentText, startFrom: _currentPosition);
    }
  }

  static Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  static void onComplete(VoidCallback callback) {
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      callback();
    });
  }

  static void onProgress(Function(int start, int end, int total) callback) =>
      _tts.setProgressHandler((text, start, end, word) {
        _currentPosition = start;
        callback(start, end, text.length);
      });
  // Backward 30 seconds
  static Future<void> seekBackward(int seconds) async {
    if (_currentText.isEmpty) return;

    // حساب الوقت بالثواني تقريبي (حسب السرعة)
    final approximateCharsPerSecond = 12.0; // متوسط سرعة القراءة
    final charsToGoBack = (seconds * approximateCharsPerSecond).toInt();

    int newPosition = _currentPosition - charsToGoBack;
    if (newPosition < 0) newPosition = 0;

    _currentPosition = newPosition;

    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 150));

    final remainingText = _currentText.substring(newPosition);
    await _tts.speak(remainingText);
  }
}
