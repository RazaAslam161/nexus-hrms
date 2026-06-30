import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Reusable text style presets beyond what the TextTheme provides.
/// Use these for specialized UI elements (stats, badges, timers, etc.)
class AppTextStyles {
  AppTextStyles._();

  // ── Stat / Metric Display (Space Grotesk for that geometric SaaS feel) ──
  static TextStyle get statValue => GoogleFonts.spaceGrotesk(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -1.2,
    height: 1.1,
  );

  static TextStyle get statLabel => GoogleFonts.outfit(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    letterSpacing: 0.3,
  );

  // ── Badge / Tag ──
  static TextStyle get badge => GoogleFonts.outfit(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
  );

  // ── Overline ──
  static TextStyle get overline => GoogleFonts.outfit(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.textTertiary,
    letterSpacing: 1.5,
  );

  // ── Button Variants ──
  static TextStyle get buttonSmall => GoogleFonts.outfit(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.25,
  );

  // ── Navigation ──
  static TextStyle get navLabel => GoogleFonts.outfit(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
  );

  // ── Brand Wordmark ──
  static TextStyle get wordmark => GoogleFonts.spaceGrotesk(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 2,
  );

  // ── Timer / Clock (monospace reads better for live time) ──
  static TextStyle get timer => GoogleFonts.spaceGrotesk(
    fontSize: 46,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1,
  );

  static TextStyle get timerSmall => GoogleFonts.spaceGrotesk(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );
}
