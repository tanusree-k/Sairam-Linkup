// lib/app/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Soft Pastel & Sky Blue Palette — Calm, Minimalistic, Professional
  static const Color primary = Color(0xFF4A90D9);       // Soft Sky / Cornflower Blue
  static const Color primaryLight = Color(0xFF7CB9F0);  // Pastel Sky Blue
  static const Color primaryDark = Color(0xFF2E6DA4);   // Balanced Soft Navy Blue
  static const Color secondary = Color(0xFF5FA8E8);     // Light Sky Accent
  static const Color secondaryLight = Color(0xFF93C5FD);
  static const Color secondaryDark = Color(0xFF3B7BBF);

  // Subtle White, Ice-Blue & Cool Grey Surfaces
  static const Color background = Color(0xFFF6F9FC);     // Soft Cloud Grey-White
  static const Color surface = Color(0xFFFFFFFF);        // Pure White Card
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Subtle Cool Grey Track
  static const Color cardBg = Color(0xFFFFFFFF);

  // Soft Pastel Tints (Low saturation, comfortable on eyes)
  static const Color clayBlue = Color(0xFFEAF3FC);       // Pastel Ice Blue
  static const Color clayGreen = Color(0xFFEAF7F1);      // Soft Mint Tint
  static const Color clayPurple = Color(0xFFF0F4FA);     // Soft Periwinkle Tint
  static const Color clayOrange = Color(0xFFFEF6EC);     // Soft Warm Cream
  static const Color clayPink = Color(0xFFF9EFF4);       // Soft Rose Tint
  static const Color clayYellow = Color(0xFFFEF9EA);     // Soft Ivory

  // Comfortable High-Contrast Text Palette
  static const Color textPrimary = Color(0xFF1E293B);    // Soft Charcoal Slate
  static const Color textSecondary = Color(0xFF475569);  // Balanced Slate Grey
  static const Color textMuted = Color(0xFF64748B);      // Accessible Muted Grey
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Subtle Hairline Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);         // Subtle Cool Grey Border
  static const Color divider = Color(0xFFF1F5F9);        // Soft Divider

  // Muted Semantic Colors (Comfortable, never harsh)
  static const Color error = Color(0xFFD65A5A);          // Soft Coral Red
  static const Color warning = Color(0xFFD98E32);        // Soft Amber
  static const Color success = Color(0xFF349B6E);        // Soft Sage Green
  static const Color info = Color(0xFF4A90D9);           // Soft Sky Blue

  // Category Accents (Harmonious Pastel-Balanced Tones)
  static const Color academic = Color(0xFF5A7AC7);
  static const Color cultural = Color(0xFFB56E92);
  static const Color technical = Color(0xFF4A90D9);
  static const Color career = Color(0xFF349B6E);
  static const Color sports = Color(0xFFD98E32);
  static const Color general = Color(0xFF64748B);

  // Role Accents
  static const Color studentAccent = Color(0xFF4A90D9);
  static const Color staffAccent = Color(0xFF3A7CA5);
  static const Color managementAccent = Color(0xFF5A7AC7);

  // Glass overlay
  static const Color glassWhite = Color(0xEBFFFFFF);
  static const Color glassBorder = Color(0xFFE2E8F0);
}
