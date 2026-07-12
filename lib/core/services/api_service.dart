import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/books/book_detail/models/similar_artist_model%20.dart';
import 'package:learnova/features/navigation/course/home/models/course_model.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 120),
      receiveTimeout: const Duration(seconds: 120),
    ),
  );

  ApiService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await PreferencesHelper.getToken();

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          options.headers['Accept'] = 'application/json';

          return handler.next(options);
        },
      ),
    );
  }

  // ============================================================
  // ✅ طرق البحث الجديدة - بتستخدم Routes الـ Laravel بتاعتك
  // ============================================================

  /// البحث العام - بيستخدم Route: GET /api/search/global?q={query}
  Future<List<dynamic>> globalSearch(String query) async {
    try {
      final response = await _dio.get(
        '/search/global',
        queryParameters: {'q': query},
      );

      final results = response.data['results'] as Map<String, dynamic>? ?? {};
      final books = results['books'] as List<dynamic>? ?? [];

      return books; // نرجع الكتب فقط للبساطة (يمكنك إضافة authors بعدين)
    } on DioException catch (e) {
      throw Exception('Global search failed: ${e.message}');
    }
  }

  /// بحث متخصص - بيستخدم Route: GET /api/search/filter/{type}?q={query}
  /// type: 'book' أو 'author'
  Future<List<dynamic>> searchByType(String type, String query) async {
    try {
      final response = await _dio.get(
        '/search/filter/$type',
        queryParameters: {'q': query},
      );

      if (response.data is List) return response.data;
      if (response.data is Map && response.data['data'] != null) {
        return response.data['data'];
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Search by $type failed: ${e.message}');
    }
  }

  /// جلب البيانات الأولية للصفحة الفاضية (زي الـ topics مثلاً)
  /// بيستخدم Route: GET /api/search/initial
  Future<Map<String, dynamic>> getInitialSearchData() async {
    try {
      final response = await _dio.get('/search/initial');
      return response.data['data'] ?? response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load initial search data: ${e.message}');
    }
  }

  /// مسح سجل البحث (اختياري)
  /// مسح سجل البحث (اختياري)
  Future<void> clearSearchHistory({String? id}) async {
    try {
      final String url = id != null ? '/search/history/$id' : '/search/history';
      await _dio.delete(url);
    } on DioException catch (e) {
      print('Failed to clear search history: ${e.response?.data ?? e.message}');
      rethrow; // أو throw Exception...
    }
  }

  /// بحث عام سريع (مفيد في الـ Search Screen)
  Future<List<dynamic>> search(String query) async {
    if (query.length < 2) return [];
    return globalSearch(query);
  }

  /// جلب الـ Recent Searches
  /// بيستخدم Route: GET /api/search/initial
  Future<List<dynamic>> getRecentSearches() async {
    try {
      final response = await _dio.get('/search/initial');
      final data = response.data['data'];
      // متوقع إن الباك يرجع: { "recent_searches": [...] }
      if (data is Map && data['recent_searches'] != null) {
        return data['recent_searches'] as List<dynamic>;
      }
      return data as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load recent searches: ${e.message}');
    }
  }
  // ============================================================
  // 📚 طرق قديمة محتاجة تتعدل عشان تتناسب مع الـ Laravel routes
  // ============================================================

  /// جلب بيانات الـ Home
  Future<Map<String, dynamic>> getHomeData() async {
    try {
      final response = await _dio.get('/home');
      return response.data['data'] ?? response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load home data: ${e.message}');
    }
  }

  /// جلب كل الكتب - التعديل: استخدم '/discover' بدل '/books'
  Future<List<dynamic>> getAllBooks() async {
    try {
      final response = await _dio.get('/books');

      final data = response.data;

      // 👇 أهم سطر
      return data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load books: ${e.message}');
    }
  }

  /// جلب تفاصيل كتاب معين
  Future<Map<String, dynamic>> getBookDetail(String bookId) async {
    try {
      // هذا الـ route مش موجود في الـ routes المرفوعة،
      // لكن ممكن يكون موجود في الـ DiscoveryController أو محتاج تضيفه
      final response = await _dio.get('/books/$bookId');
      return response.data['data'] ?? response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load book detail: ${e.message}');
    }
  }

  /// تفعيل/إلغاء المفضلة للكتاب
  Future<void> toggleBookFavorite(String bookId) async {
    try {
      await _dio.post('/favorites/book/$bookId');
    } on DioException catch (e) {
      throw Exception('Failed to toggle favorite: ${e.message}');
    }
  }

  Future<void> toggleAuthorFavorite(String authorId) async {
    try {
      await _dio.post('/favorites/author/$authorId');
    } on DioException catch (e) {
      throw Exception('Failed to toggle author follow: ${e.message}');
    }
  }

  Future<List<dynamic>> getFavoriteBooks() async {
    try {
      final response = await _dio.get('/favorites/book');

      return response.data['data'] as List<dynamic>;
    } on DioException {
      throw Exception('Failed to load favorites');
    }
  }

  Future<List<dynamic>> getFavoriteAuthors() async {
    final response = await _dio.get('/favorites/author');
    return response.data['data'] as List<dynamic>;
  }

  /// جلب قائمة الـ Top Trending 20 (بيرجع books + meta فيها title/subtitle)
  Future<Map<String, dynamic>> getTrending20() async {
    try {
      final response = await _dio.get('/discover/trending-20');

      final data = response.data['data'] as List<dynamic>;
      final meta = response.data['meta'] as Map<String, dynamic>?;

      return {
        'books': data,
        'title': meta?['title'] ?? 'Top Trending 20',
        'subtitle': meta?['subtitle'] ?? '',
      };
    } on DioException catch (e) {
      throw Exception('Failed to load trending books: ${e.message}');
    }
  }

  /// جلب بيانات الـ Discover الرئيسية (categories + charts + كل القوائم)
  Future<Map<String, dynamic>> getDiscoverData() async {
    try {
      final response = await _dio.get('/discover');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load discover data: ${e.message}');
    }
  }

  /// Top Free 20
  Future<Map<String, dynamic>> getTopFree20() async {
    try {
      final response = await _dio.get('/discover/free-20');
      final data = response.data['data'] as List<dynamic>;
      final meta = response.data['meta'] as Map<String, dynamic>?;
      return {
        'books': data,
        'title': meta?['title'] ?? 'Top Free 20',
        'subtitle': meta?['subtitle'] ?? '',
      };
    } on DioException catch (e) {
      throw Exception('Failed to load free books: ${e.message}');
    }
  }

  /// كتب موضوع/تصنيف معين
  Future<List<dynamic>> getBooksByTopic(String topicId) async {
    try {
      final response = await _dio.get('/discover/category/$topicId');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load topic books: ${e.message}');
    }
  }

  Future<void> logListen(String bookId) async {
    try {
      await _dio.post('/books/$bookId/listen');
    } on DioException catch (e) {
      throw Exception('Failed to log listen: ${e.message}');
    }
  }
  // lib/core/services/api_service.dart

  Future<List<dynamic>> getRecentlyPlayed() async {
    try {
      final response = await _dio.get(
        '/home',
      ); // أو '/history' لو عندك route خاص

      final data = response.data['data'] as Map<String, dynamic>?;

      return data?['recently_played'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load recently played: ${e.message}');
    }
  }

  /// حذف كتاب من Recently Played / History
  Future<bool> removeFromHistory(String bookId) async {
    try {
      final response = await _dio.delete('/books/$bookId/history');

      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException {
      return false;
    }
  }

  /// بروفايل المؤلف الكامل (بيانات + كتب + فنانين مشابهين)
  /// Route: GET /authors/{id}/profile
  Future<Map<String, dynamic>> getAuthorProfile(String authorId) async {
    try {
      final response = await _dio.get('/authors/$authorId/profile');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load author profile: ${e.message}');
    }
  }

  Future<List<SimilarArtistModel>> getSimilarArtists(int authorId) async {
    final response = await _dio.get('/authors/$authorId/profile');

    final artists = response.data['data']['similar_artists'] as List;

    return artists.map((e) => SimilarArtistModel.fromJson(e)).toList();
  }

  Future<List<dynamic>> getAuthors() async {
    try {
      final response = await _dio.get('/authors');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load authors: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getCourseHomeData() async {
    try {
      final response = await _dio.get('/courses/home');

      return response.data['data'];
    } on DioException catch (e) {
      throw Exception('Failed to load course home data: ${e.message}');
    }
  }

  // Future<Map<String, dynamic>> getCourseDetail(int id) async {
  //   final response = await _dio.get('/courses/$id');
  //   return response.data['data'];
  // }
  Future<CourseModel> getCourseDetail(int id) async {
    final response = await _dio.get('/courses/$id');
    return CourseModel.fromJson(response.data['data']);
  }

  Future<List<dynamic>> getAllCourses() async {
    final response = await _dio.get('/courses');
    // لو الـ response شكله { "data": [...] }
    return response.data['data'] as List;
  }

  // في ApiService.dart
  Future<Map<String, dynamic>> getCourseDiscoverData() async {
    try {
      final response = await _dio.get('/courses/discover');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load course discover data: ${e.message}');
    }
  }

  /// Top Trending Courses (20)
  Future<Map<String, dynamic>> getCourseTrending20() async {
    try {
      final response = await _dio.get('/courses/trending-20');
      final data = response.data['data'] as List<dynamic>? ?? [];
      final meta = response.data['meta'] as Map<String, dynamic>?;

      return {
        'courses': data,
        'title': meta?['title'] ?? 'Top Trending Courses',
        'subtitle': meta?['subtitle'] ?? 'mix by Nubook',
      };
    } on DioException catch (e) {
      throw Exception('Failed to load trending courses: ${e.message}');
    }
  }

  /// Top Free Courses
  Future<Map<String, dynamic>> getCourseTopFree20() async {
    try {
      final response = await _dio.get('/courses/free-20');
      final data = response.data['data'] as List<dynamic>? ?? [];
      final meta = response.data['meta'] as Map<String, dynamic>?;

      return {
        'courses': data,
        'title': meta?['title'] ?? 'Top Free Courses',
        'subtitle': meta?['subtitle'] ?? 'mix by Nubook',
      };
    } on DioException catch (e) {
      throw Exception('Failed to load free courses: ${e.message}');
    }
  }

  /// كورسات حسب التصنيف
  Future<List<dynamic>> getCoursesByCategory(String categoryId) async {
    try {
      final response = await _dio.get('/courses/category/$categoryId');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load courses by category: ${e.message}');
    }
  }

  // ============================================================
  // أضف الميثودين دول جوا كلاس ApiService في api_service.dart
  // بعد getCoursesByCategory مباشرةً
  // ============================================================

  /// بحث في الكورسات
  /// بيجيب كل الكورسات ويفلتر محلياً (أو اعمله على الباك لو عندك route مخصص)
  Future<List<dynamic>> searchCourses(String query) async {
    try {
      if (query.length < 2) return [];

      // لو عندك route مخصص زي /courses/search?q=xxx استخدمه مباشرةً:
      // final response = await _dio.get('/courses/search', queryParameters: {'q': query});
      // return response.data['data'] as List<dynamic>;

      // أو نجيب كل الكورسات ونفلتر (مؤقتاً لو مفيش route بحث خاص)
      final response = await _dio.get(
        '/courses/search',
        queryParameters: {'q': query},
      );

      if (response.data is List) return response.data;
      if (response.data['data'] != null) {
        return response.data['data'] as List<dynamic>;
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Course search failed: ${e.message}');
    }
  }

  /// بحث في الإنستراكتورز
  Future<List<dynamic>> searchInstructors(String query) async {
    try {
      if (query.length < 2) return [];

      // جيب كل الإنستراكتورز من endpoint موجود أصلاً
      final response = await _dio.get('/instructors');
      final all = response.data['data'] as List<dynamic>? ?? [];

      // فلتر محلياً
      return all
          .where(
            (i) =>
                i['name']?.toString().toLowerCase().contains(
                  query.toLowerCase(),
                ) ??
                false,
          )
          .toList();
    } on DioException catch (e) {
      throw Exception('Instructor search failed: ${e.message}');
    }
  }

  /// جلب الكورسات المفضلة
  Future<List<dynamic>> getFavoriteCourses() async {
    try {
      final response = await _dio.get('/favorites/course');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load favorite courses: ${e.message}');
    }
  }

  /// تفعيل/إلغاء مفضلة الكورس
  Future<void> toggleCourseFavorite(String courseId) async {
    try {
      await _dio.post('/favorites/course/$courseId');
    } on DioException catch (e) {
      throw Exception('Failed to toggle course favorite: ${e.message}');
    }
  }

  Future<List<dynamic>> getRecentlyWatchedCourses() async {
    try {
      final response = await _dio.get('/courses/continue-watching');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load course history: ${e.message}');
    }
  }

  Future<bool> removeCourseFromHistory(String courseId) async {
    try {
      final response = await _dio.delete('/courses/$courseId/history');
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException {
      return false;
    }
  }

  /// تسجيل تقدم في درس معين داخل كورس
  Future<void> logCourseLessonWatch({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      await _dio.post('/courses/$courseId/lessons/$lessonId/watch');
    } on DioException catch (e) {
      debugPrint('Failed to log course watch: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getInstructorProfile(String instructorId) async {
    final response = await _dio.get('/instructors/$instructorId/profile');
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<void> toggleInstructorFavorite(String instructorId) async {
    await _dio.post('/favorites/instructor/$instructorId');
  }

  Future<void> updateCourseProgress({
    required String courseId,
    required String lessonId,
    int position = 0,
  }) async {
    try {
      await _dio.post(
        '/courses/$courseId/progress',
        data: {'lesson_id': lessonId, 'position': position, 'completed': false},
      );
    } on DioException catch (e) {
      debugPrint('Failed to update progress: ${e.message}');
    }
  }

  Future<List<dynamic>> getInstructors() async {
    final response = await _dio.get('/instructors');
    return response.data['data'] as List<dynamic>;
  }

  Future<List<dynamic>> getFavoriteInstructors() async {
    final response = await _dio.get('/favorites/instructor');
    return response.data['data'] as List<dynamic>;
  }

  Future<List<dynamic>> getBookReviews(String bookId) async {
    final response = await _dio.get('/books/$bookId/reviews');
    return response.data['data'] as List<dynamic>;
  }

  Future<void> submitBookReview({
    required String bookId,
    required int rating,
    required String comment,
  }) async {
    await _dio.post(
      '/books/$bookId/reviews',
      data: {'rating': rating, 'comment': comment},
    );
  }

  /// جلب الـ Topics/Categories الحقيقية من الباك إند/// جلب التصنيفات الحقيقية من الباك إند
  Future<List<dynamic>> getTopics() async {
    try {
      final response = await _dio.get('/topics');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to load topics: ${e.message}');
    }
  }

  /// حفظ التصنيفات المختارة على السيرفر
  Future<void> saveTopics(List<int> categoryIds) async {
    try {
      await _dio.post('/topics/save', data: {'category_ids': categoryIds});
    } on DioException catch (e) {
      throw Exception('Failed to save topics: ${e.message}');
    }
  }

  /// AI Semantic Search (الأهم دلوقتي)
  Future<List<dynamic>> aiSemanticSearch(String query) async {
    try {
      if (query.length < 2) return [];

      final response = await _dio.post(
        '/ai/search/semantic',
        data: {'query': query},
      );

      final data = response.data['data'];

      if (data is List) return data;

      // لو الباك رجع { "data": [...] }
      if (data is Map && data['data'] != null) {
        return data['data'] as List<dynamic>;
      }

      return [];
    } on DioException catch (e) {
      print('AI Semantic Search failed: ${e.message}');
      // fallback للبحث العادي
      return globalSearch(query);
    }
  }
}
