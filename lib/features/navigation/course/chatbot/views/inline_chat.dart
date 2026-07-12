import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_cubit.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_state.dart';
import 'package:learnova/features/navigation/chatbot/domain/entities/chat_message.dart';
import 'package:learnova/features/navigation/chatbot/presentation/widgets/chat_bubble.dart';
import 'package:learnova/features/navigation/chatbot/presentation/widgets/typing_indicator.dart';

// ── Quick chips ───────────────────────────────────────────────────────────────

class _QuickChip {
  final String label;
  final IconData icon;
  final String prompt;
  const _QuickChip({
    required this.label,
    required this.icon,
    required this.prompt,
  });
}

const List<_QuickChip> _quickChips = [
  _QuickChip(
    label: 'Summarize',
    icon: Icons.summarize_outlined,
    prompt: 'Please summarize the key points of this lesson in bullet points.',
  ),
  _QuickChip(
    label: 'Make Exam',
    icon: Icons.quiz_outlined,
    prompt:
        'Create a short quiz with 5 questions and answers based on this lesson.',
  ),
  _QuickChip(
    label: 'Explain',
    icon: Icons.lightbulb_outline,
    prompt:
        'Explain the main concept of this lesson in simple terms for a beginner.',
  ),
  _QuickChip(
    label: 'Key Terms',
    icon: Icons.label_outline,
    prompt:
        'List and define the most important terms and vocabulary from this lesson.',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────

class InlineChatSheet extends StatefulWidget {
  final int? lessonId;
  const InlineChatSheet({super.key, this.lessonId});

  @override
  State<InlineChatSheet> createState() => _InlineChatSheetState();
}

class _InlineChatSheetState extends State<InlineChatSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  List<Map<String, dynamic>> _conversations = [];
  // أضيفيها مع باقي المتغيرات
  bool _showHistory = false;
  int? _selectedConversationId;

  @override
  void initState() {
    super.initState();
    _textController.addListener(
      () => setState(() => _hasText = _textController.text.trim().isNotEmpty),
    );
    context.read<ChatCubit>().startChatWithLesson(widget.lessonId);
    _loadConversations();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    try {
      final token = await PreferencesHelper.getToken();
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/chat/conversations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        setState(
          () => _conversations = (jsonDecode(res.body) as List)
              .cast<Map<String, dynamic>>(),
        );
      }
    } catch (_) {}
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

  void _send() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    context.read<ChatCubit>().sendMessage(text, lessonId: widget.lessonId);
    _loadConversations();
  }

  void _sendChip(String prompt) {
    context.read<ChatCubit>().sendMessage(prompt, lessonId: widget.lessonId);
    _loadConversations();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatDate(String? d) {
    if (d == null) return '';
    final dt = DateTime.tryParse(d)?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return 'Today ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(), // ← اضغط برا يقفل
      behavior: HitTestBehavior.opaque,
      child: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.4,
        maxChildSize: 0.93,
        snap: true,
        snapSizes: const [0.4, 0.72, 0.93],
        builder: (_, sheetScrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // ── Drag handle ──
                _buildHandle(),

                // ── Header ──
                _buildHeader(context),

                const Divider(height: 1, color: Color(0xFFEEEEEE)),

                // ── Messages ──
                Expanded(
                  child: _showHistory
                      ? _buildHistoryList()
                      : _buildChatMessages(),
                ),

                // ── Quick chips ──
                _buildQuickChips(),

                // ── Input bar ──
                _buildInputBar(bottomPadding),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFDDDDDD),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.myGradient,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learnova AI',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ftext,
                  ),
                ),
                Text(
                  'Lesson assistant',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // ✅ بدّلي _buildHistoryButton(context) بده
          IconButton(
            icon: Icon(
              _showHistory ? Icons.chat_bubble_outline : Icons.history,
              color: AppColors.textSecondary,
              size: 20,
            ),
            tooltip: _showHistory ? 'Back to chat' : 'Chat history',
            onPressed: () {
              setState(() => _showHistory = !_showHistory);
              if (_showHistory) _loadConversations();
            },
          ),

          IconButton(
            icon: const Icon(
              Icons.add_comment_outlined,
              color: AppColors.textSecondary,
              size: 20,
            ),
            tooltip: 'New chat',
            onPressed: () async {
              await context.read<ChatCubit>().resetChat();
              if (context.mounted) {
                context.read<ChatCubit>().startChatWithLesson(widget.lessonId);
                setState(() => _showHistory = false); // ← ارجع للـ chat
              }
            },
          ),

          IconButton(
            icon: const Icon(
              Icons.close,
              color: AppColors.textSecondary,
              size: 20,
            ),
            onPressed: () => Navigator.of(context).pop(),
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
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.myGradient,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Ask me anything about this lesson!',
            style: TextStyle(
              color: AppColors.ftext,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'I\'ve read the lesson content and ready to help.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String error) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFCCCC)),
      ),
      child: Text(
        error,
        style: const TextStyle(color: Color(0xFFCC0000), fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildQuickChips() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: _quickChips.map(_buildChip).toList()),
      ),
    );
  }

  Widget _buildChip(_QuickChip chip) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => _sendChip(chip.prompt),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFFE5196).withOpacity(0.45),
            ),
            color: const Color(0xFFFE5196).withOpacity(0.06),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(chip.icon, size: 14, color: const Color(0xFFFE5196)),
              const SizedBox(width: 5),
              Text(
                chip.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFE5196),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar(double bottomPadding) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, 12 + bottomPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Suggested quick questions
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              maxLines: 4,
              minLines: 1,
              maxLength: 1000,
              buildCounter:
                  (
                    _, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'Ask about this lesson...',
                hintStyle: const TextStyle(
                  color: Color(0xFFBBBBBB),
                  fontSize: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Color(0xFFFE5196),
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _send,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _hasText ? AppColors.myGradient : null,
                color: _hasText ? null : const Color(0xFFEEEEEE),
              ),
              child: Icon(
                Icons.send_rounded,
                color: _hasText ? Colors.white : const Color(0xFFBBBBBB),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessages() {
    return BlocConsumer<ChatCubit, ChatState>(
      listener: (_, state) {
        if (state is ChatLoaded || state is ChatError) _scrollToBottom();
      },
      builder: (_, state) {
        List<ChatMessage> messages = [];
        String? error;
        if (state is ChatLoaded) messages = state.messages;
        if (state is ChatError) {
          messages = state.messages;
          error = state.error;
        }

        if (messages.isEmpty && state is! ChatError) return _buildEmptyState();

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: messages.length + (error != null ? 1 : 0),
          itemBuilder: (_, i) {
            if (error != null && i == messages.length) {
              return _buildErrorBanner(error);
            }
            final msg = messages[i];
            if (msg.isLoading) return const TypingIndicator();
            return ChatBubble(message: msg);
          },
        );
      },
    );
  }

  Widget _buildHistoryList() {
    if (_conversations.isEmpty) {
      return const Center(
        child: Text(
          'No chat history yet',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        final id = conv['id'] as int;
        return ListTile(
          leading: const Icon(
            Icons.chat_bubble_outline,
            size: 18,
            color: AppColors.textSecondary,
          ),
          title: Text(
            conv['title'] ?? 'Chat',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AppColors.ftext),
          ),
          subtitle: Text(
            '${_formatDate(conv['updated_at'])} • ${conv['messages_count'] ?? 0} msgs',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: IconButton(
            icon: const Icon(
              Icons.delete_outline,
              size: 18,
              color: AppColors.textSecondary,
            ),
            onPressed: () => _deleteConversation(id),
          ),
          onTap: () {
            context.read<ChatCubit>().loadConversation(id);
            setState(() => _showHistory = false); // ارجع للـ chat
          },
        );
      },
    );
  }
}
