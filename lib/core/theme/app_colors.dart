import 'package:flutter/material.dart';

class AppColors {
  static const Color brandTeal = Color(0xFF00A884);
  static const Color brandDeep = Color(0xFF008069);
  static const Color darkBg = Color(0xFF0B141A);
  static const Color lightBg = Color(0xFFF2F4F5);

  // WhatsApp Story-inspired palette (balanced for Light & Dark readability)
  static const List<Color> whatsappStoryColors = [
    Color(0xFF16222A), // Deep Slate
    Color(0xFF004D40), // Emerald Ink
    Color(0xFF4A1F49), // Plum Story
    Color(0xFF6D3B22), // Warm Rust
    Color(0xFF1E4E79), // Cobalt Calm
    Color(0xFF374151), // Graphite
    Color(0xFFF6F2E9), // Notebook Cream
    Color(0xFFE7F5EE), // Mint Paper
    Color(0xFFFCE8EC), // Rose Paper
    Color(0xFFE9F1FC), // Sky Paper
  ];

  // Word / Xiaomi marker highlights
  static const List<Color> highlightColors = [
    Color(0xFFFFF176),
    Color(0xFFA5D6A7),
    Color(0xFF81D4FA),
    Color(0xFFF48FB1),
  ];

  static Color readableTextColor(Color background) {
    return background.computeLuminance() > 0.45
        ? const Color(0xFF111B21)
        : const Color(0xFFF7F8FA);
  }
}