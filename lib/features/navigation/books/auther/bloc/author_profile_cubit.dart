// lib/features/navigation/author/bloc/author_profile_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';
import '../models/author_profile_model.dart';

abstract class AuthorProfileState {}

class AuthorProfileLoading extends AuthorProfileState {}

class AuthorProfileLoaded extends AuthorProfileState {
  final AuthorProfileModel author;
  AuthorProfileLoaded(this.author);
}

class AuthorProfileError extends AuthorProfileState {
  final String message;
  AuthorProfileError(this.message);
}

class AuthorProfileCubit extends Cubit<AuthorProfileState> {
  AuthorProfileCubit() : super(AuthorProfileLoading());

  Future<void> fetchAuthorProfile(String authorId) async {
    emit(AuthorProfileLoading());
    try {
      final data = await ApiService().getAuthorProfile(authorId);
      emit(AuthorProfileLoaded(AuthorProfileModel.fromJson(data)));
    } catch (e) {
      emit(AuthorProfileError(e.toString()));
    }
  }

  Future<void> toggleFollow() async {
    if (state is! AuthorProfileLoaded) return;
    final current = (state as AuthorProfileLoaded).author;

    // تحديث فوري في الواجهة (Optimistic update)
    final updated = current.copyWith(
      isFollowed: !current.isFollowed,
      followersCount: current.isFollowed
          ? current.followersCount - 1
          : current.followersCount + 1,
    );
    emit(AuthorProfileLoaded(updated));

    try {
      await ApiService().toggleAuthorFavorite(current.id.toString());
    } catch (e) {
      // لو فشل الطلب، رجّع الحالة القديمة
      emit(AuthorProfileLoaded(current));
    }
  }
}
