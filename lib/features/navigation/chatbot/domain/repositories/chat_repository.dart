import '../entities/chat_message.dart';

abstract class ChatRepository {
  Future<ChatMessage> sendMessage(
    String message,
    List<ChatMessage> history, {
    int? lessonId, // ← named parameter بالـ {}
  });
  Future<void> clearConversation();
  Future<void> setConversationId(int id);
}
