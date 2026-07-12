import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message_model.dart';
import '../../domain/entities/chat_message.dart';

abstract class ChatRemoteDataSource {
  Future<ChatMessageModel> sendMessage(
    String message,
    List<ChatMessage> history, {
    int? lessonId, // ← named parameter بالـ {}
  });
  Future<void> clearConversation();
  Future<void> setConversationId(int id);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final http.Client client;
  static const String _baseUrl = AppConstants.baseUrl;
  static const String _convKey = 'current_conversation_id';

  ChatRemoteDataSourceImpl({required this.client});

  Future<int?> _getConversationId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_convKey);
  }

  @override
  Future<void> setConversationId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_convKey, id);
  }

  @override
  Future<void> clearConversation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_convKey);
  }

  @override
  Future<ChatMessageModel> sendMessage(
    String message,
    List<ChatMessage> history, {
    int? lessonId, // ← جديد
  }) async {
    final token = await PreferencesHelper.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('User not authenticated');
    }

    final conversationId = await _getConversationId();

    final historyJson = history
        .where((m) => !m.isLoading)
        .map(
          (m) => {
            'role': m.role == MessageRole.user ? 'user' : 'assistant',
            'content': m.content,
          },
        )
        .toList();

    final body = {
      'message': message,
      'history': historyJson,
      'conversation_id': conversationId,
      if (lessonId != null) 'lesson_id': lessonId, // ← جديد
    };
    print('📤 Sending: $body');

    final response = await client.post(
      Uri.parse('$_baseUrl/chatbot/message'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['conversation_id'] != null) {
        await setConversationId(json['conversation_id'] as int);
      }
      return ChatMessageModel.fromJson(json);
    } else {
      throw Exception('فشل الاتصال بالسيرفر: ${response.statusCode}');
    }
  }
}
