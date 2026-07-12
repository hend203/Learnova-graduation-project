import 'package:dio/dio.dart';
import 'package:learnova/core/constants/app_constants.dart';

class PasswordResetService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  /// يبعت الـ OTP على الإيميل
  Future<void> sendOtp(String email) async {
    try {
      await _dio.post('/forgot-password/send-otp', data: {'email': email});
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// يتحقق من الـ OTP
  Future<void> verifyOtp(String email, String otp) async {
    try {
      await _dio.post(
        '/forgot-password/verify-otp',
        data: {'email': email, 'otp': otp},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// يعمل reset للباسورد الجديد
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _dio.post(
        '/forgot-password/reset',
        data: {
          'email': email,
          'otp': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    // لو السيرفر رجّع رسالة واضحة (زي 'Invalid or expired OTP')
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (data is Map && data['errors'] != null) {
      // أخطاء الـ validation بتاعة لارافيل
      final errors = data['errors'] as Map;
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'انتهت مهلة الاتصال، حاول مرة أخرى';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'تعذر الاتصال بالسيرفر';
    }
    return 'حدث خطأ غير متوقع';
  }
}
