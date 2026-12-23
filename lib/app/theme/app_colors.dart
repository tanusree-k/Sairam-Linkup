// lib/app/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Palette - Academic Navy & Cobalt Blue
  static const Color primary = Color(0xFF1D4ED8);       // Cobalt Royal Blue
  static const Color primaryLight = Color(0xFF3B82F6);  // Bright Blue
  static const Color primaryDark = Color(0xFF0F296D);   // Deep Academic Navy
  static const Color secondary = Color(0xFF0284C7);     // Ocean Sky Accent
  static const Color secondaryLight = Color(0xFF38BDF8);
  static const Color secondaryDark = Color(0xFF0369A1);

  // Canvas & Surface Hierarchy
  static const Color background = Color(0xFFF3F5F9);     // Soft Neutral Slate Canvas
  static const Color surface = Color(0xFFFFFFFF);        // Pure Crisp White Card
  static const Color surfaceVariant = Color(0xFFEEF2F6); // Subtle Input / Pill Track
  static const Color cardBg = Color(0xFFFFFFFF);

  // Subtle Semantic Surface Tints (Light 50-level)
  static const Color clayBlue = Color(0xFFEFF6FF);       // Blue 50
  static const Color clayGreen = Color(0xFFECFDF5);      // Emerald 50
  static const Color clayPurple = Color(0xFFF5F3FF);     // Violet 50
  static const Color clayOrange = Color(0xFFFFFBEB);     // Amber 50
  static const Color clayPink = Color(0xFFFDF2F8);       // Rose 50
  static const Color clayYellow = Color(0xFFFEFCE8);     // Yellow 50

  // High-Contrast Typography Palette
  static const Color textPrimary = Color(0xFF111827);    // Ink Charcoal (Gray 900)
  static const Color textSecondary = Color(0xFF4B5563);  // Balanced Slate (Gray 600)
  static const Color textMuted = Color(0xFF6B7280);      // Accessible Muted (Gray 500)
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Hairline Borders & Dividers
  static const Color border = Color(0xFFE5E7EB);         // Crisp Gray 200
  static const Color divider = Color(0xFFF3F4F6);        // Soft Gray 100

  // Status & Semantic Colors
  static const Color error = Color(0xFFDC2626);          // Red 600
  static const Color warning = Color(0xFFD97706);        // Amber 600
  static const Color success = Color(0xFF059669);        // Emerald 600
  static const Color info = Color(0xFF0284C7);           // Sky 600

  // Refined Category Accents
  static const Color academic = Color(0xFF4338CA);       // Indigo 700
  static const Color cultural = Color(0xFFBE185D);       // Rose 700
  static const Color technical = Color(0xFF1D4ED8);      // Cobalt 700
  static const Color career = Color(0xFF059669);         // Emerald 600
  static const Color sports = Color(0xFFD97706);         // Amber 600
  static const Color general = Color(0xFF4B5563);        // Slate 600

  // Role Accents
  static const Color studentAccent = Color(0xFF1D4ED8);
  static const Color staffAccent = Color(0xFF0284C7);
  static const Color managementAccent = Color(0xFF4338CA);

  // Glass overlay
  static const Color glassWhite = Color(0xE6FFFFFF);
  static const Color glassBorder = Color(0xFFE5E7EB);
}
