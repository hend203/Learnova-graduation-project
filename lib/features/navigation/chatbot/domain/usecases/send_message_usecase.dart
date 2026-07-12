import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository repository;
  SendMessageUseCase(this.repository);

  Future<ChatMessage> call(
    String message,
    List<ChatMessage> history, {
    int? lessonId, // ← جديد
  }) {
    return repository.sendMessage(message, history, lessonId: lessonId);
  }
}
