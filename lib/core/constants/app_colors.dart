import 'package:flutter/material.dart';

/// Central color palette for ReviewBox — emerald/teal green matching
/// the app's brand mockup, with a deep navy splash/dark tone.
class AppColors {
  AppColors._();

  // ── Brand ────────────────────────────────────────────────
  static const Color primary = Color(0xFF10B981);       // emerald green (main brand)
  static const Color primaryDark = Color(0xFF059669);
  static const Color primaryLight = Color(0xFF6EE7B7);
  static const Color accent = Color(0xFF34D399);         // lighter mint accent
  static const Color secondary = Color(0xFF0EA5A4);      // teal, secondary actions

  // ── Splash / dark hero ───────────────────────────────────
  static const Color splashDark = Color(0xFF0B1220);     // near-black navy (splash bg)

  // ── Semantic ─────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Review-specific ──────────────────────────────────────
  static const Color star = Color(0xFFFBBF24);
  static const Color upvote = Color(0xFF22C55E);
  static const Color downvote = Color(0xFFEF4444);

  // ── Category colors (mess / restaurant / gadget) ─────────
  static const Color categoryMess = Color(0xFFF59E0B);       // warm amber
  static const Color categoryRestaurant = Color(0xFFEC4899); // pink
  static const Color categoryGadget = Color(0xFF3B82F6);     // blue

  // ── Light theme neutrals ─────────────────────────────────
  static const Color lightBackground = Color(0xFFF7FAF9);  // soft mint-white
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF15201D);
  static const Color lightTextSecondary = Color(0xFF6B7674);
  static const Color lightDivider = Color(0xFFE4EBE9);

  // ── Dark theme neutrals ──────────────────────────────────
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF16201D);
  static const Color darkTextPrimary = Color(0xFFF1F5F3);
  static const Color darkTextSecondary = Color(0xFF9BA8A5);
  static const Color darkDivider = Color(0xFF283330);

  // ── Gradients ────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [splashDark, Color(0xFF122A22)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Helper: color for a category name ────────────────────
  static Color forCategory(String category) {
    switch (category.toLowerCase()) {
      case 'mess':
      case 'messes':
        return categoryMess;
      case 'restaurant':
      case 'restaurants':
      case 'food':
        return categoryRestaurant;
      case 'gadget':
      case 'gadgets':
        return categoryGadget;
      default:
        return primary;
    }
  }
}
