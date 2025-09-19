import 'package:flutter/material.dart';

class AppColors {
  // Base dark background
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);

  // Text colors
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;

  // Accent colors
  static const Color accent = Color(0xFF6A11CB);
  static const Color accent2 = Color(0xFF2575FC);

  // Gradient for buttons, app bar, etc.
  static const LinearGradient mainGradient = LinearGradient(
    colors: [accent, accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
