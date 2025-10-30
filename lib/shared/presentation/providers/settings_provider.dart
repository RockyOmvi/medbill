import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/settings_service.dart';

final settingsServiceProvider = Provider((ref) => SettingsService());

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return ThemeModeNotifier(settingsService);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SettingsService _settingsService;

  ThemeModeNotifier(this._settingsService) : super(ThemeMode.system) {
    _init();
  }

  Future<void> _init() async {
    state = await _settingsService.getThemeMode();
  }

  Future<void> setThemeMode(ThemeMode theme) async {
    await _settingsService.setThemeMode(theme);
    state = theme;
  }
}

final currencySymbolProvider = StateNotifierProvider<CurrencySymbolNotifier, String>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return CurrencySymbolNotifier(settingsService);
});

class CurrencySymbolNotifier extends StateNotifier<String> {
  final SettingsService _settingsService;

  CurrencySymbolNotifier(this._settingsService) : super('₹') {
    _init();
  }

  Future<void> _init() async {
    state = await _settingsService.getCurrencySymbol();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await _settingsService.setCurrencySymbol(symbol);
    state = symbol;
  }
}

final geminiApiKeyProvider = StateNotifierProvider<GeminiApiKeyNotifier, String?>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return GeminiApiKeyNotifier(settingsService);
});

class GeminiApiKeyNotifier extends StateNotifier<String?> {
  final SettingsService _settingsService;

  GeminiApiKeyNotifier(this._settingsService) : super(null) {
    _init();
  }

  Future<void> _init() async {
    state = await _settingsService.getGeminiApiKey();
  }

  Future<void> setApiKey(String apiKey) async {
    await _settingsService.setGeminiApiKey(apiKey);
    state = apiKey;
  }
}