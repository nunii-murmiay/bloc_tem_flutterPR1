import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../settings_repository.dart';

// Events
@immutable
abstract class SettingsEvent {}

class LoadSettings extends SettingsEvent {}

class ToggleTheme extends SettingsEvent {
  final bool isDarkTheme;
  ToggleTheme(this.isDarkTheme);
}

class UpdateName extends SettingsEvent {
  final String name;
  UpdateName(this.name);
}

class ToggleShowHints extends SettingsEvent {
  final bool showHints;
  ToggleShowHints(this.showHints);
}

class ClearError extends SettingsEvent {}

// States
@immutable
class SettingsState {
  final bool isDarkTheme;
  final String userName;
  final bool showHints;
  final bool isLoading;
  final String? errorMessage;
  final DateTime? lastUpdated;

  const SettingsState({
    this.isDarkTheme = false,
    this.userName = '',
    this.showHints = true,
    this.isLoading = false,
    this.errorMessage,
    this.lastUpdated,
  });

  SettingsState copyWith({
    bool? isDarkTheme,
    String? userName,
    bool? showHints,
    bool? isLoading,
    String? errorMessage,
    DateTime? lastUpdated,
  }) {
    return SettingsState(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      userName: userName ?? this.userName,
      showHints: showHints ?? this.showHints,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingsState &&
        other.isDarkTheme == isDarkTheme &&
        other.userName == userName &&
        other.showHints == showHints &&
        other.isLoading == isLoading &&
        other.errorMessage == errorMessage &&
        other.lastUpdated == lastUpdated;
  }

  @override
  int get hashCode {
    return Object.hash(
      isDarkTheme,
      userName,
      showHints,
      isLoading,
      errorMessage,
      lastUpdated,
    );
  }
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository repository;

  SettingsBloc(this.repository) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleTheme>(_onToggleTheme);
    on<UpdateName>(_onUpdateName);
    on<ToggleShowHints>(_onToggleShowHints);
    on<ClearError>(_onClearError);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.isLoading) return;

    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    try {
      final settings = await repository.loadSettings();

      emit(state.copyWith(
        isDarkTheme: settings['isDarkTheme'] ?? false,
        userName: settings['userName'] ?? '',
        showHints: settings['showHints'] ?? true,
        isLoading: false,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Не удалось загрузить настройки: ${e.toString()}',
        lastUpdated: DateTime.now(),
      ));
    }
  }

  Future<void> _onToggleTheme(
    ToggleTheme event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.isLoading) return;

    final previousTheme = state.isDarkTheme;

    // Оптимистичное обновление UI
    emit(state.copyWith(
      isDarkTheme: event.isDarkTheme,
      errorMessage: null,
    ));

    try {
      await repository.saveTheme(event.isDarkTheme);
      emit(state.copyWith(
        isDarkTheme: event.isDarkTheme,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      // Откат к предыдущему состоянию при ошибке
      emit(state.copyWith(
        isDarkTheme: previousTheme,
        errorMessage: 'Не удалось сохранить тему: ${e.toString()}',
        lastUpdated: DateTime.now(),
      ));
    }
  }

  Future<void> _onUpdateName(
    UpdateName event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.isLoading) return;

    final previousName = state.userName;

    // Оптимистичное обновление UI
    emit(state.copyWith(
      userName: event.name,
      errorMessage: null,
    ));

    try {
      await repository.saveName(event.name);
      emit(state.copyWith(
        userName: event.name,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      // Откат к предыдущему имени при ошибке
      emit(state.copyWith(
        userName: previousName,
        errorMessage: 'Не удалось сохранить имя: ${e.toString()}',
        lastUpdated: DateTime.now(),
      ));
    }
  }

  Future<void> _onToggleShowHints(
    ToggleShowHints event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.isLoading) return;

    final previousShowHints = state.showHints;

    // Оптимистичное обновление UI
    emit(state.copyWith(
      showHints: event.showHints,
      errorMessage: null,
    ));

    try {
      await repository.saveShowHints(event.showHints);
      emit(state.copyWith(
        showHints: event.showHints,
        errorMessage: null,
        lastUpdated: DateTime.now(),
      ));
    } catch (e) {
      // Откат к предыдущему состоянию при ошибке
      emit(state.copyWith(
        showHints: previousShowHints,
        errorMessage:
            'Не удалось сохранить настройку подсказок: ${e.toString()}',
        lastUpdated: DateTime.now(),
      ));
    }
  }

  void _onClearError(
    ClearError event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(errorMessage: null));
  }

  // Дополнительные публичные методы для удобства
  void loadSettings() => add(LoadSettings());
  void toggleTheme(bool isDarkTheme) => add(ToggleTheme(isDarkTheme));
  void updateName(String name) => add(UpdateName(name));
  void toggleShowHints(bool showHints) => add(ToggleShowHints(showHints));
  void clearError() => add(ClearError());
}
