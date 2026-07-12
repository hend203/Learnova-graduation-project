class EditProfileState {
  final bool loading;
  final bool isSuccess;
  final String? error;

  const EditProfileState({
    this.loading = false,
    this.isSuccess = false,
    this.error,
  });

  EditProfileState copyWith({
    bool? loading,
    bool? isSuccess,
    String? error,
  }) {
    return EditProfileState(
      loading: loading ?? this.loading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
    );
  }

  factory EditProfileState.initial() {
    return const EditProfileState();
  }
}