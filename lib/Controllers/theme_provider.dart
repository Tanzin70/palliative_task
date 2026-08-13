import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeViewModel extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  ThemeViewModel() {
    _loadThemePreference();
  }
  Future<void> _loadThemePreference() async {
    _isDarkMode = await StorageService.isDarkMode();
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await StorageService.saveDarkMode(_isDarkMode);
    notifyListeners();
  }
}
