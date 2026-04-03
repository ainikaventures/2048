import 'package:flutter/material.dart';

class AppColors {
  // Brand palette
  static const primary = Color(0xFFB89A5A);
  static const secondary = Color(0xFF3A3A3A);
  static const tertiary = Color(0xFFF2F1EE);
  static const neutral = Color(0xFF0D0D0D);

  // Background presets (5 swatches in Settings)
  static const backgroundOptions = [
    Color(0xFFFFFFFF), // White
    Color(0xFFF2F1EE), // Cream (tertiary)
    Color(0xFFE5E0D8), // Warm grey
    Color(0xFFD4C4A0), // Tan
    Color(0xFFB89A5A), // Gold (primary)
  ];

  // Board and cell
  static const boardBackground = Color(0xFFE0DAD0);
  static const cellEmpty = Color(0xFFCCC5B9);

  // Tile colors by value
  static Color tileBackground(int value) {
    switch (value) {
      case 2:
        return const Color(0xFFF9F7F4);
      case 4:
        return const Color(0xFFEDE7D9);
      case 8:
        return const Color(0xFFD4C4A0);
      case 16:
        return const Color(0xFFC9A84C);
      case 32:
        return const Color(0xFFB89A5A);
      case 64:
        return const Color(0xFF9C8040);
      case 128:
        return const Color(0xFF856828);
      case 256:
        return const Color(0xFF6E5416);
      case 512:
        return const Color(0xFF574108);
      case 1024:
        return const Color(0xFF3F2E00);
      case 2048:
        return const Color(0xFF3A3A3A);
      default:
        return const Color(0xFF1A1A1A);
    }
  }

  static Color tileForeground(int value) {
    if (value <= 8) return const Color(0xFF3A3A3A);
    return Colors.white;
  }
}
