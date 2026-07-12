import 'package:learnova/core/constants/app_constants.dart';

class LessonModel {
  final int id;
  final int courseId;
  final String title;
  final String videoUrl;
  final String? pdfUrl;
  final int durationSeconds;
  final int order;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.videoUrl,
    this.pdfUrl,
    required this.durationSeconds,
    required this.order,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final rawVideo = json['video_url'];
    String videoUrl = '';

    if (rawVideo != null && rawVideo.toString().isNotEmpty) {
      String path = rawVideo.toString().trim();

      if (path.startsWith('http')) {
        videoUrl = path; // الـ resource بيرجع URL كامل
      } else {
        // استخرج الـ base URL من AppConstants
        final base = AppConstants.baseUrl.replaceAll('/api', '');
        videoUrl = '$base/storage/${path.replaceFirst('/storage/', '')}';
      }
    }

    return LessonModel(
      id: json['id'],
      courseId: json['course_id'] ?? 0,
      title: json['title'] ?? '',
      videoUrl: videoUrl,
      pdfUrl: json['pdf_url'],
      durationSeconds: json['duration_seconds'] ?? 0,
      order: json['order'] ?? 0,
    );
  }
  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return '${hours}h ${remainingMinutes}m';
    }
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
}
