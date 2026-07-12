import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../../domain/entities/chat_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  final int? lessonId; // ← جديد
  const ChatScreen({super.key, this.lessonId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, dynamic>> _conversations = [];
  bool _loadingHistory = false;

  @override
  void initState() {
    super.initState();
    _loadConversations();
    if (widget.lessonId != null) {
      context.read<ChatCubit>().startChatWithLesson(widget.lessonId);
    }
  }

  Future<void> _loadConversations() async {
    setState(() => _loadingHistory = true);
    try {
      final token = await PreferencesHelper.getToken();
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/chat/conversations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() => _conversations = data.cast<Map<String, dynamic>>());
      }
    } catch (_) {}
    setState(() => _loadingHistory = false);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr)?.toLocal();
    if (date == null) return '';
    final now = DateTime.now();
    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return 'Today ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _deleteConversation(int id) async {
    try {
      final token = await PreferencesHelper.getToken();
      await http.delete(
        Uri.parse('${AppConstants.baseUrl}/chat/conversations/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      _loadConversations();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.myGradient,
                      ),
                      child: const Icon(
                        Icons.smart_toy_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Chat History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ftext,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: _loadConversations,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.myGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await context.read<ChatCubit>().resetChat();
                      context.read<ChatCubit>().startChat();
                      if (mounted) Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    label: const Text(
                      'New Chat',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _loadingHistory
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFE5196),
                        ),
                      )
                    : _conversations.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.textSecondary,
                              size: 40,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No chats yet',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _conversations.length,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemBuilder: (context, index) {
                          final conv = _conversations[index];
                          return ListTile(
                            leading: const Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            title: Text(
                              conv['title'] ?? 'Chat',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.ftext,
                              ),
                            ),
                            subtitle: Text(
                              '${_formatDate(conv['updated_at'])} • ${conv['messages_count'] ?? 0} messages',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.textSecondary,
                                size: 18,
                              ),
                              onPressed: () => _deleteConversation(conv['id']),
                            ),
                            onTap: () {
                              // فتح الشات القديم
                              context.read<ChatCubit>().loadConversation(
                                conv['id'],
                              );
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.ftext,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.myGradient,
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                color: AppColors.background,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learnova AI',
                  style: TextStyle(
                    color: AppColors.ftext,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Support Agent',
                  style: TextStyle(color: AppColors.ftext, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppColors.ftext),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.greyBackground, height: 1),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listener: (context, state) {
                if (state is ChatLoaded || state is ChatError) {
                  _scrollToBottom();
                }
              },
              builder: (context, state) {
                List<ChatMessage> messages = [];
                String? errorMsg;
                if (state is ChatLoaded) messages = state.messages;
                if (state is ChatError) {
                  messages = state.messages;
                  errorMsg = state.error;
                }
                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.greyBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Learnova AI • Today',
                        style: TextStyle(color: AppColors.ftext, fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: messages.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final msg = messages[index];
                                if (msg.isLoading) {
                                  return const TypingIndicator();
                                }
                                return ChatBubble(message: msg);
                              },
                            ),
                    ),
                    if (errorMsg != null)
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFFCCCC)),
                        ),
                        child: Text(
                          errorMsg,
                          style: const TextStyle(
                            color: Color(0xFFCC0000),
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          ChatInputBar(
            onSend: (text) async {
              await context.read<ChatCubit>().sendMessage(
                text,
                lessonId: widget.lessonId, // ← بعته
              );
              _loadConversations();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFF77062), Color(0xFFFE5196)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFE5196).withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hello! How can I help you?',
            style: TextStyle(
              color: Color(0xFF333333),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pick a topic or type a question!',
            style: TextStyle(color: Color(0xFF999999), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
