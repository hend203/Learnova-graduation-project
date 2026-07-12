import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  ChatRepositoryImpl({required this.remoteDataSource});

 @override
Future<ChatMessage> sendMessage(
  String message,
  List<ChatMessage> history, {
  int? lessonId,
}) async {
  return await remoteDataSource.sendMessage(
    message,
    history,
    lessonId: lessonId,
  );
}

  @override
  Future<void> clearConversation() async {
    await remoteDataSource.clearConversation();
  }

  @override
  Future<void> setConversationId(int id) async {
    await remoteDataSource.setConversationId(id);
  }
}
