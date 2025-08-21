import 'package:flutter/material.dart';

/// Minimal professional dark theme
/// Clean, crisp, and fast - optimized for productivity
class AppColors {
  // Primary minimal palette
  static const Color primary = Color(0xFF2563EB);          // Clean blue
  static const Color primaryDark = Color(0xFF1D4ED8);      // Darker blue
  static const Color primaryLight = Color(0xFF3B82F6);     // Light blue
  
  // Accent colors - minimal
  static const Color accent = Color(0xFF06B6D4);           // Clean cyan
  static const Color accentDark = Color(0xFF0891B2);       // Darker cyan
  static const Color accentLight = Color(0xFF22D3EE);      // Light cyan
  
  // Status colors - professional
  static const Color success = Color(0xFF10B981);          // Clean green
  static const Color warning = Color(0xFFF59E0B);          // Clean amber
  static const Color danger = Color(0xFFEF4444);           // Clean red
  static const Color info = Color(0xFF3B82F6);             // Clean blue
  
  // Minimal dark backgrounds
  static const Color backgroundPrimary = Color(0xFF0F172A);     // Deep slate
  static const Color backgroundSecondary = Color(0xFF1E293B);   // Slate 800
  static const Color backgroundTertiary = Color(0xFF334155);    // Slate 700
  
  // Clean text colors
  static const Color textPrimary = Color(0xFFF8FAFC);       // Slate 50
  static const Color textSecondary = Color(0xFFCBD5E1);     // Slate 300
  static const Color textTertiary = Color(0xFF94A3B8);      // Slate 400
  
  // Simple surface colors
  static const Color surface = Color(0xFF1E293B);           // Slate 800
  static const Color surfaceElevated = Color(0xFF334155);   // Slate 700
  static const Color surfaceHigh = Color(0xFF475569);       // Slate 600
  
  // Clean borders
  static const Color borderLight = Color(0xFF334155);       // Slate 700
  static const Color borderMedium = Color(0xFF475569);      // Slate 600
  static const Color borderBright = Color(0xFF64748B);      // Slate 500
  
  // Minimal overlays
  static const Color overlay = Color(0x0A000000);           // Subtle overlay
  static const Color overlayMedium = Color(0x1A000000);     // Medium overlay
  static const Color overlayHeavy = Color(0x4D000000);      // Heavy overlay
  
  // Clean interaction states
  static const Color hoverOverlay = Color(0x0F2563EB);      // Blue hover
  static const Color pressedOverlay = Color(0x1F2563EB);    // Blue pressed
  static const Color focusedBorder = Color(0xFF2563EB);     // Blue focus
} 