import 'package:flutter/material.dart';

/// Centralized color palette for the NEXUS HRMS dark theme.
///
/// Mirrors the "Meta Labs Tech / NEXUS HRMS" web identity:
/// deep plum surfaces, violet primary, soft-violet secondary and an amber
/// accent. Token *names* are preserved for backwards compatibility — the
/// legacy `accentBlue`/`accentPurple` names now map onto the violet brand
/// colours so the whole app re-skins from this single file.
class AppColors {
  AppColors._();

  // ── Base Surfaces (deep plum) ──
  static const Color background = Color(0xFF16101F); // --color-base
  static const Color surface = Color(0xFF1B1337); // --color-surface
  static const Color card = Color(0xFF1F1636); // --color-card-bg
  static const Color cardHover = Color(0xFF261B45);
  static const Color elevated = Color(0xFF2A224A); // --color-panel
  static const Color panel = Color(0xFF2A224A);

  // ── Borders (subtle light hairlines) ──
  static const Color border = Color(0x1AFFFFFF); // white @ 10%
  static const Color borderLight = Color(0x24FFFFFF); // white @ ~14%
  static const Color borderFocused = Color(0xFF9A85FF);

  // ── Brand Accents (MetaLabs deep-violet) ──
  // Values tuned to the metalabstech.com logo palette (deep violet #5B2A86
  // family), brightened for legibility on the dark plum surfaces.
  // Legacy token names kept so the whole app re-skins from this single file.
  static const Color accentBlue = Color(0xFF7C3AED); // primary
  static const Color accentBlueDark = Color(0xFF6D28D9); // primary-dark
  static const Color accentBlueLight = Color(0xFF9A85FF);
  static const Color accentPurple = Color(0xFF9A85FF); // secondary
  static const Color accentPurpleDark = Color(0xFF7C3AED);
  static const Color accentPurpleLight = Color(0xFFB9A8FF);
  static const Color accentCyan = Color(0xFF22D3EE);

  // ── Semantic brand aliases (preferred going forward) ──
  static const Color primary = Color(0xFF7C3AED);
  static const Color secondary = Color(0xFF9A85FF);
  static const Color brandDeep = Color(0xFF5B2A86); // exact logo violet
  static const Color accentAmber = Color(0xFFFFC107); // --color-accent
  static const Color accent = Color(0xFFFFC107);

  // ── Glow Colors (for special effects) ──
  static const Color neonBlueGlow = Color(0x337C3AED);
  static const Color neonPurpleGlow = Color(0x339A85FF);

  // ── Gradient Presets ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6D28D9), Color(0xFF9A85FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amberGradient = LinearGradient(
    colors: [Color(0xFFFFC107), Color(0xFFFF9800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFF1B1337), Color(0xFF2A224A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1F1636), Color(0xFF251A40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Text Colors ──
  static const Color textPrimary = Color(0xFFF5F1FF); // --color-text
  static const Color textSecondary = Color(0xFFA8A2C5); // --color-muted
  static const Color textTertiary = Color(0xFF7C7596);
  static const Color textDisabled = Color(0xFF514A6E);

  // ── Status Colors ──
  static const Color success = Color(0xFF34D399);
  static const Color successDark = Color(0xFF10B981);
  static const Color successLight = Color(0xFF6EE7B7);
  static const Color warning = Color(0xFFFFC107);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFCD34D);
  static const Color error = Color(0xFFFB7185);
  static const Color errorDark = Color(0xFFE11D48);
  static const Color errorLight = Color(0xFFFDA4AF);
  static const Color info = Color(0xFF9A85FF);

  // ── Status Background Colors (Subtle) ──
  static const Color successBg = Color(0x1A34D399);
  static const Color warningBg = Color(0x1AFFC107);
  static const Color errorBg = Color(0x1AFB7185);
  static const Color infoBg = Color(0x1A9A85FF);

  // ── Attendance Feature Colors ──
  static const Color clockedIn = Color(0xFF34D399);
  static const Color clockedOut = Color(0xFFFB7185);
  static const Color onBreak = Color(0xFFFFC107);
  static const Color absent = Color(0xFF7C7596);

  // ── Leave Feature Colors ──
  static const Color leaveApproved = Color(0xFF34D399);
  static const Color leavePending = Color(0xFFFFC107);
  static const Color leaveRejected = Color(0xFFFB7185);

  // ── Shimmer / Skeleton ──
  static const Color shimmerBase = Color(0xFF1F1636);
  static const Color shimmerHighlight = Color(0xFF2A224A);

  // ── Overlay ──
  static const Color overlay = Color(0xCC0B0717);
  static const Color overlayLight = Color(0x800B0717);
}
