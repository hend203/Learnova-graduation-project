import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/api_service.dart';
import '../models/instructor_profile_model.dart';

abstract class InstructorProfileState {}

class InstructorProfileLoading extends InstructorProfileState {}

class InstructorProfileLoaded extends InstructorProfileState {
  final InstructorProfileModel instructor;
  InstructorProfileLoaded(this.instructor);
}

class InstructorProfileError extends InstructorProfileState {
  final String message;
  InstructorProfileError(this.message);
}

class InstructorProfileCubit extends Cubit<InstructorProfileState> {
  InstructorProfileCubit() : super(InstructorProfileLoading());

  Future<void> fetchInstructorProfile(String instructorId) async {
    emit(InstructorProfileLoading());
    try {
      final data = await ApiService().getInstructorProfile(instructorId);
      emit(InstructorProfileLoaded(InstructorProfileModel.fromJson(data)));
    } catch (e) {
      emit(InstructorProfileError(e.toString()));
    }
  }

  Future<void> toggleFollow() async {
    if (state is! InstructorProfileLoaded) return;
    final current = (state as InstructorProfileLoaded).instructor;

    // Optimistic update زي الـ Author
    final updated = current.copyWith(
      isFollowed: !current.isFollowed,
      followersCount: current.isFollowed
          ? current.followersCount - 1
          : current.followersCount + 1,
    );
    emit(InstructorProfileLoaded(updated));

    try {
      await ApiService().toggleInstructorFavorite(current.id.toString());
    } catch (e) {
      emit(InstructorProfileLoaded(current)); // revert لو فشل
    }
  }
}
