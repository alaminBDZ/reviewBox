import 'package:flutter/material.dart';

/// Comprehensive Tailwind CSS Design System Engine for Flutter.
/// Provides Tailwind CSS color palettes, typography scales, spacing tokens,
/// border radius utilities, shadows, ring borders, and component helpers.
class TailwindColors {
  TailwindColors._();

  // Emerald / Teal (Brand Primary)
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal600 = Color(0xFF0D9488);

  // Slate (Neutrals & Dark Mode)
  static const Color slate950 = Color(0xFF020617);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);

  // Semantics & Status
  static const Color amber400 = Color(0xFFFBBF24); // Rating Star
  static const Color amber500 = Color(0xFFF59E0B); // Warning / Hot
  static const Color rose500 = Color(0xFFF43F5E);  // Error / Dislike
  static const Color sky500 = Color(0xFF0EA5E9);   // Info / Link
  static const Color violet500 = Color(0xFF8B5CF6);// Special / Feature

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [emerald500, teal600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [slate950, slate900, Color(0xFF064E3B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class TailwindRadius {
  TailwindRadius._();

  static const double sm = 4.0;
  static const double md = 6.0;
  static const double lg = 8.0;
  static const double xl = 12.0;
  static const double xl2 = 16.0;
  static const double xl3 = 24.0;
  static const double full = 9999.0;
}

class TailwindShadows {
  TailwindShadows._();

  static List<BoxShadow> sm = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> md = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> lg = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.12),
      blurRadius: 15,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 18,
          spreadRadius: 1,
          offset: const Offset(0, 6),
        ),
      ];
}

/// Tailwind CSS Utility Component Helpers for Flutter
class TailwindTheme {
  TailwindTheme._();

  /// Tailwind styled container: `bg-slate-800/80 rounded-2xl ring-1 ring-slate-700/50 shadow-lg`
  static Widget card({
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    Color? borderColor,
    double borderRadius = TailwindRadius.xl2,
    List<BoxShadow>? boxShadow,
  }) {
    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? TailwindColors.slate200,
          width: 1.0,
        ),
        boxShadow: boxShadow ?? TailwindShadows.md,
      ),
      child: child,
    );
  }

  /// Tailwind styled badge: `px-2.5 py-1 text-xs font-semibold rounded-full`
  static Widget badge({
    required String label,
    Color? backgroundColor,
    Color? textColor,
    IconData? icon,
  }) {
    final bg = backgroundColor ?? TailwindColors.emerald100;
    final txt = textColor ?? TailwindColors.emerald600;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(TailwindRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: txt),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: txt,
            ),
          ),
        ],
      ),
    );
  }
}
