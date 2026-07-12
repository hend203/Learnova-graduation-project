import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/services/profile_service.dart';
import 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final ProfileService service;

  EditProfileCubit(this.service)
      : super(const EditProfileState());

  Future<void> updateProfile({
    required String name,
    required String birthDate,
    required String gender,
  }) async {
    emit(state.copyWith(loading: true, error: null));

    try {
      await service.updateProfile(
        name: name,
        birthDate: birthDate,
        gender: gender,
      );

      emit(state.copyWith(
        loading: false,
        isSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }

  void resetState() {
    emit(const EditProfileState());
  }
}