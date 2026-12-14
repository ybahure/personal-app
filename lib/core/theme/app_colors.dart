import 'package:flutter/material.dart';

class AccentPreset {
  final String name;
  final Color color;

  const AccentPreset(this.name, this.color);
}

class AppColors {
  // Default athletic accent & curated presets
  static const Color seed = Color(0xFFA3E635); // Electric Lime

  static const List<AccentPreset> accentPresets = [
    AccentPreset('Electric Lime', Color(0xFFA3E635)),
    AccentPreset('Volt Cyan', Color(0xFF22D3EE)),
    AccentPreset('Blaze Orange', Color(0xFFFF6D00)),
    AccentPreset('Crimson', Color(0xFFF43F5E)),
    AccentPreset('Cobalt', Color(0xFF3B82F6)),
  ];

  // Athletic surface hierarchy
  static const Color darkCanvas = Color(0xFF0B0D10);
  static const Color darkCard = Color(0xFF13171D);
  static const Color darkElevated = Color(0xFF1C222B);

  static const Color lightCanvas = Color(0xFFF5F7FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFE9EEF4);
  static const Color lightInk = Color(0xFF0F172A);

  // Difficulty colors (consistent in both modes)
  static const Color beginner = Color(0xFF4CAF50);
  static const Color intermediate = Color(0xFFFFA726);
  static const Color advanced = Color(0xFFEF5350);

  // Activity colors
  static const Color gym = Color(0xFF4CAF50);
  static const Color run = Color(0xFF42A5F5);
  static const Color swim = Color(0xFF26C6DA);
  static const Color football = Color(0xFFFF7043);
  static const Color tt = Color(0xFFEC407A);
  static const Color badminton = Color(0xFFAB47BC);
  static const Color hockey = Color(0xFF26A69A);
  static const Color tennis = Color(0xFFFDD835);
  static const Color basketball = Color(0xFFFF6D00);
  static const Color cricket = Color(0xFF00897B);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color error = Color(0xFFEF5350);

  // Category accent colors for exercise cards
  static const Map<String, Color> bodyPartColors = {
    'chest': Color(0xFFE53935),
    'back': Color(0xFF1E88E5),
    'shoulders': Color(0xFFFB8C00),
    'upper arms': Color(0xFF8E24AA),
    'lower arms': Color(0xFFAB47BC),
    'upper legs': Color(0xFF43A047),
    'lower legs': Color(0xFF66BB6A),
    'cardio': Color(0xFFE91E63),
    'waist': Color(0xFF00ACC1),
    'neck': Color(0xFF78909C),
  };

  static Color getBodyPartColor(String bodyPart) {
    return bodyPartColors[bodyPart.toLowerCase()] ?? seed;
  }
}
