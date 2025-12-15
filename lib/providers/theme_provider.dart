// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true;
  Color _primaryColor = Color(0xFF1DB954);

  bool get isDarkMode => _isDarkMode;
  Color get primaryColor => _primaryColor;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  Color get backgroundColor => _isDarkMode ? Color(0xFF191414) : Colors.white;
  Color get cardColor => _isDarkMode ? Color(0xFF282828) : Colors.grey[200]!;
  Color get textColor => _isDarkMode ? Colors.white : Colors.black;
  Color get subtextColor => Colors.grey;
}