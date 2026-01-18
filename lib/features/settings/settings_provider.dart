import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

class AppSettings {
  final ThemeMode themeMode;
  final double textScale;
  final String selectedModel;

  AppSettings({
    required this.themeMode,
    required this.textScale,
    required this.selectedModel,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? textScale,
    String? selectedModel,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      selectedModel: selectedModel ?? this.selectedModel,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return AppSettings(
      themeMode: ThemeMode.system,
      textScale: 1.0,
      selectedModel: 'gemini-3-flash-preview',
    );
  }

  Future<void> loadSettings() async {
    final storage = ref.read(storageServiceProvider);
    final themeStr = await storage.getThemeMode();
    final scale = await storage.getTextScale();
    final model = await storage.getModel();

    ThemeMode mode;
    switch (themeStr) {
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      default:
        mode = ThemeMode.system;
    }

    state = AppSettings(
      themeMode: mode,
      textScale: scale,
      selectedModel: model,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final storage = ref.read(storageServiceProvider);
    String modeStr;
    switch (mode) {
      case ThemeMode.light:
        modeStr = 'light';
        break;
      case ThemeMode.dark:
        modeStr = 'dark';
        break;
      default:
        modeStr = 'system';
    }
    await storage.saveThemeMode(modeStr);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    final storage = ref.read(storageServiceProvider);
    await storage.saveTextScale(scale);
  }

  Future<void> setSelectedModel(String model) async {
    state = state.copyWith(selectedModel: model);
    final storage = ref.read(storageServiceProvider);
    await storage.saveModel(model);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);
