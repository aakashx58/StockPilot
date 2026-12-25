import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../enums/app_theme_mode.dart';

/// User-selectable appearance mode persisted in `shared_preferences`.
///
/// Event-driven [Bloc] (no Cubit): [ThemeStarted] restores the saved mode and
/// [ThemeToggled] flips light <-> dark and persists it under [storageKey].
class ThemeState extends Equatable {
  const ThemeState(this.mode);

  final AppThemeMode mode;

  bool get isDark => mode == AppThemeMode.dark;
  ThemeMode get materialMode =>
      isDark ? ThemeMode.dark : ThemeMode.light;

  @override
  List<Object?> get props => [mode];
}

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

final class ThemeStarted extends ThemeEvent {
  const ThemeStarted();
}

final class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(this._prefs) : super(const ThemeState(AppThemeMode.light)) {
    on<ThemeStarted>(_onStarted);
    on<ThemeToggled>(_onToggled);
  }

  static const storageKey = 'theme_mode';
  static const _darkValue = 'dark';
  static const _lightValue = 'light';

  final SharedPreferences _prefs;

  void _onStarted(ThemeStarted event, Emitter<ThemeState> emit) {
    final saved = _prefs.getString(storageKey);
    if (saved != null) {
      emit(
        ThemeState(saved == _darkValue ? AppThemeMode.dark : AppThemeMode.light),
      );
    }
  }

  Future<void> _onToggled(
    ThemeToggled event,
    Emitter<ThemeState> emit,
  ) async {
    final next = state.isDark ? AppThemeMode.light : AppThemeMode.dark;
    emit(ThemeState(next));
    await _prefs.setString(
      storageKey,
      next == AppThemeMode.dark ? _darkValue : _lightValue,
    );
  }
}
