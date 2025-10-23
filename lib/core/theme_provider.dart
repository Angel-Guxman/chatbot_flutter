import 'package:flutter/material.dart';
import 'storage_service.dart';

class ThemeProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  ThemeMode _selectedThemeMode = ThemeMode.system;

  ThemeProvider() {
    _loadThemeMode();
  }

  ThemeMode get selectedThemeMode => _selectedThemeMode;

  /// Cargar tema guardado
  Future<void> _loadThemeMode() async {
    try {
      final savedTheme = await _storage.loadThemeMode();
      if (savedTheme != null) {
        _selectedThemeMode = _parseThemeMode(savedTheme);
        notifyListeners();
      }
    } catch (e) {
      print('Error al cargar tema: $e');
    }
  }

  /// Guardar y aplicar tema
  Future<void> setSelectedThemeMode(ThemeMode themeMode) async {
    _selectedThemeMode = themeMode;
    await _storage.saveThemeMode(_themeModeToString(themeMode));
    notifyListeners();
  }

  // Métodos de conveniencia
  Future<void> setLightMode() => setSelectedThemeMode(ThemeMode.light);
  Future<void> setDarkMode() => setSelectedThemeMode(ThemeMode.dark);
  Future<void> setSystemMode() => setSelectedThemeMode(ThemeMode.system);

  bool get isLightMode => _selectedThemeMode == ThemeMode.light;
  bool get isDarkMode => _selectedThemeMode == ThemeMode.dark;
  bool get isSystemMode => _selectedThemeMode == ThemeMode.system;

  String get themeModeString {
    switch (_selectedThemeMode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
      case ThemeMode.system:
        return 'Sistema';
    }
  }

  // Conversión de ThemeMode a String
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  // Conversión de String a ThemeMode
  ThemeMode _parseThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
