import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/home/models/book_model.dart'; // ← Fix 1: import
import 'chat_state.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_message_usecase.dart';

class ChatCubit extends Cubit<ChatState> {
  final SendMessageUseCase sendMessageUseCase;
  static const String _baseUrl = AppConstants.baseUrl;

  int? _currentConversationId; // ← Fix 2: أضيفي الـ field

  ChatCubit({required this.sendMessageUseCase}) : super(ChatInitial());

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void startChat() {
    _messages = [];
    emit(ChatLoaded(messages: _messages));
  }

  Future<void> loadConversation(int conversationId) async {
    emit(ChatLoaded(messages: []));
    try {
      final token = await PreferencesHelper.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/chat/conversations/$conversationId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final msgs = (data['messages'] as List).map((m) {
          return ChatMessage(
            id: m['id'].toString(),
            content: m['content'],
            role: m['role'] == 'user' ? MessageRole.user : MessageRole.bot,
            timestamp: DateTime.parse(m['created_at']),
          );
        }).toList();

        _messages = msgs;
        await sendMessageUseCase.repository.setConversationId(conversationId);
        emit(ChatLoaded(messages: _messages));
      }
    } catch (e) {
      emit(ChatError(messages: _messages, error: 'فشل تحميل المحادثة'));
    }
  }

  Future<void> sendMessage(String text, {int? lessonId}) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    final loadingMessage = ChatMessage(
      id: 'loading',
      content: '',
      role: MessageRole.bot,
      timestamp: DateTime.now(),
      isLoading: true,
    );

    _messages = [..._messages, userMessage, loadingMessage];
    emit(ChatLoaded(messages: _messages));

    try {
      final botResponse = await sendMessageUseCase(
        text.trim(),
        _messages.where((m) => !m.isLoading).toList(),
        lessonId: lessonId,
      );

      _messages = _messages.where((m) => m.id != 'loading').toList()
        ..add(botResponse);
      emit(ChatLoaded(messages: _messages));
    } catch (e) {
      _messages = _messages.where((m) => m.id != 'loading').toList();
      emit(
        ChatError(
          messages: _messages,
          error: 'there was an error sending the message. Please try again.',
        ),
      );
    }
  }

  Future<void> resetChat() async {
    await sendMessageUseCase.repository.clearConversation();
    _currentConversationId = null;
    _messages = [];
    emit(ChatInitial());
  }

  Future<void> startChatWithLesson(int? lessonId) async {
    _messages = [];
    emit(ChatLoaded(messages: _messages));

    if (lessonId == null) return;

    final loadingMessage = ChatMessage(
      id: 'loading',
      content: '',
      role: MessageRole.bot,
      timestamp: DateTime.now(),
      isLoading: true,
    );
    _messages = [loadingMessage];
    emit(ChatLoaded(messages: _messages));

    try {
      final botResponse = await sendMessageUseCase(
        'قدم نفسك باختصار واشرح محتوى الدرس الحالي في جملة أو جملتين.',
        [],
        lessonId: lessonId,
      );

      _messages = [botResponse];
      emit(ChatLoaded(messages: _messages));
    } catch (e) {
      _messages = [];
      emit(ChatLoaded(messages: _messages));
    }
  }

  // ── Book Chat ────────────────────────────────────────────────────────────

  void startChatWithBook(BookModel book) {
    _currentConversationId = null;
    _messages = [
      ChatMessage(
        id: 'welcome',
        content:
            "Hello! I've read **\"${book.title}\"**. Ask me anything about it!",
        role: MessageRole.bot, // ← Fix 3: استخدمي MessageRole مش String
        timestamp: DateTime.now(), // ← Fix 4: أضيفي timestamp
        isLoading: false,
      ),
    ];
    emit(ChatLoaded(messages: _messages));
  }

  Future<void> sendMessageForBook(
    String text, {
    required BookModel book,
    String? pdfText,
  }) async {
    if (text.trim().isEmpty) return;

    final currentMessages = _messages;
    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );
    final loadingMsg = ChatMessage(
      id: 'loading',
      content: '',
      role: MessageRole.bot,
      timestamp: DateTime.now(),
      isLoading: true,
    );

    _messages = [...currentMessages, userMsg, loadingMsg];
    emit(ChatLoaded(messages: _messages));

    try {
      final token = await PreferencesHelper.getToken();
      final dio = Dio();

      final String url;
      final Map<String, dynamic> body;

      // لو في isbn → استخدمي /ai/qa/sync
      // لو مفيش → fallback لـ /books/{id}/chat
      if (book.isbn != null && book.isbn!.isNotEmpty) {
        url = '${AppConstants.baseUrl}/ai/qa/sync';
        body = {
          'isbn': book.isbn,
          'question': text.trim(),
          'pdf_text': pdfText,
        };
      } else {
        final history = currentMessages
            .where((m) => !m.isLoading)
            .map(
              (m) => {
                'role': m.role == MessageRole.user ? 'user' : 'assistant',
                'content': m.content,
              },
            )
            .toList();
        url = '${AppConstants.baseUrl}/books/${book.id}/chat';
        body = {
          'message': text.trim(),
          'history': history,
          'conversation_id': _currentConversationId,
          'pdf_text': pdfText,
        };
      }

      final response = await dio.post(
        url,
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      _messages = _messages.where((m) => m.id != 'loading').toList();

      if (response.statusCode == 200) {
        final data = response.data;

        // /ai/qa/sync بترجع data.answer
        // /books/{id}/chat بترجع message
        final String content =
            data['data']?['answer'] ?? data['message'] ?? 'عذراً، حدث خطأ.';

        _currentConversationId = data['conversation_id'];

        final botMsg = ChatMessage(
          id: DateTime.now().toString(),
          content: content,
          role: MessageRole.bot,
          timestamp: DateTime.now(),
        );
        _messages = [..._messages, botMsg];
        emit(ChatLoaded(messages: _messages));
      } else {
        emit(
          ChatError(messages: _messages, error: 'Error ${response.statusCode}'),
        );
      }
    } on DioException catch (e) {
      _messages = _messages.where((m) => m.id != 'loading').toList();
      emit(
        ChatError(messages: _messages, error: e.message ?? 'Connection error'),
      );
    }
  }
}
