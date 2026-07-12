import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/utils/preferences_helper.dart';
import 'package:learnova/core/constants/app_constants.dart';
import 'package:learnova/features/navigation/chatbot/presentation/cubit/chat_cubit.dart';
import 'package:http/http.dart' as http;
import 'package:learnova/features/navigation/chatbot/data/datasources/chat_remote_datasource.dart';
import 'package:learnova/features/navigation/chatbot/data/repositories/chat_repository_impl.dart';
import 'package:learnova/features/navigation/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:learnova/features/navigation/course/chatbot/views/inline_chat.dart';

class CourseAIFloatingActionButton extends StatefulWidget {
  final int? lessonId;
  const CourseAIFloatingActionButton({super.key, this.lessonId});

  @override
  State<CourseAIFloatingActionButton> createState() =>
      _AIFloatingActionButtonState();
}

class _AIFloatingActionButtonState extends State<CourseAIFloatingActionButton>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    // Transcribe in background if lessonId exists
    if (widget.lessonId != null) {
      try {
        final token = await PreferencesHelper.getToken();
        final dio = Dio();
        await dio.post(
          '${AppConstants.baseUrl}/lessons/${widget.lessonId}/transcribe',
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
          ),
        );
      } catch (_) {
        // Transcribe failure is non-blocking — open chat anyway
      }
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    _openInlineChat();
  }

  void _openInlineChat() {
    final cubit = ChatCubit(
      sendMessageUseCase: SendMessageUseCase(
        ChatRepositoryImpl(
          remoteDataSource: ChatRemoteDataSourceImpl(client: http.Client()),
        ),
      ),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true, // ← مهم
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: InlineChatSheet(lessonId: widget.lessonId),
      ),
    ).whenComplete(() => cubit.close());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (_, child) => Transform.scale(
          scale: _isLoading ? 1.0 : _pulseAnimation.value,
          child: child,
        ),
        child: Container(
          width: 46.w,
          height: 46.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryStart.withOpacity(0.45),
                blurRadius: 14,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Icon(Icons.smart_toy_rounded, color: Colors.white, size: 22.sp),
        ),
      ),
    );
  }
}
