import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final String language;

  const SettingsState({
    required this.language,
  });

  factory SettingsState.initial() {
    return const SettingsState(
      language: 'en',
    );
  }

  SettingsState copyWith({
    String? language,
  }) {
    return SettingsState(
      language: language ?? this.language,
    );
  }

  @override
  List<Object> get props => [language];
}