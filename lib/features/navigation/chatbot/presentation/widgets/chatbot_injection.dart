import 'package:http/http.dart' as http;
import 'package:learnova/features/navigation/chatbot/data/datasources/chat_remote_datasource.dart';
import 'package:learnova/features/navigation/chatbot/data/repositories/chat_repository_impl.dart';
import 'package:learnova/features/navigation/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_cubit.dart';


// ============================================================
// Dependency Injection — Chatbot Feature
// ============================================================
// استخدمي get_it لو عندك، أو حطي الكود ده في ملف injection_container.dart بتاعك
// ============================================================

ChatCubit createChatCubit() {
  final client = http.Client();

  final remoteDataSource = ChatRemoteDataSourceImpl(client: client);
  final repository = ChatRepositoryImpl(remoteDataSource: remoteDataSource);
  final useCase = SendMessageUseCase(repository);

  return ChatCubit(sendMessageUseCase: useCase);
}

// ============================================================
// Example usage in your widget tree:
//
// BlocProvider(
//   create: (_) => createChatCubit(),
//   child: ChatWelcomeScreen(),
// )
// ============================================================
