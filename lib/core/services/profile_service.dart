import 'package:dio/dio.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/features/navigation/profile/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 120),
      receiveTimeout: const Duration(seconds: 120),
    ),
  );

  ProfileService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token') ?? '';
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
      ),
    );
  }

  Future<UserModel> getProfile() async {
  try {
    final response = await _dio.get('/me');

    final body = response.data;

    if (body['data'] != null) {
      return UserModel.fromJson(body['data']);
    }

    return UserModel.fromJson(body);
  } on DioException catch (e) {
    throw e.response?.data['message'] ??
        'Failed to load profile';
  }
}
Future<UserModel> updateProfile({
    required String name,
    required String birthDate,
    required String gender,
  }) async {
    try {
      final response = await _dio.post(
        '/profile/update',
        data: {
          'name': name,
          'birth_date': birthDate,
          'gender': gender,
        },
      );
 
      final body = response.data;
 
      if (body == null) throw 'Empty response from server';
 
      if (body is Map && body['data'] != null) {
        return UserModel.fromJson(body['data'] as Map<String, dynamic>);
      }
 
      return UserModel.fromJson(body as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        throw 'No internet connection';
      } else if (e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionTimeout) {
        throw 'Connection timed out';
      }
 
      final errorData = e.response?.data;
      if (errorData != null && errorData['message'] != null) {
        throw errorData['message'].toString();
      }
 
      throw 'Failed to update profile: ${e.message}';
    }
  }
}