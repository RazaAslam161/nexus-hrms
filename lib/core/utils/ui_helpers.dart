import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable spacing widgets for consistent layout.
class AppSpacing {
  AppSpacing._();

  // ── Vertical Spacing ──
  static const SizedBox v4 = SizedBox(height: 4);
  static const SizedBox v8 = SizedBox(height: 8);
  static const SizedBox v12 = SizedBox(height: 12);
  static const SizedBox v16 = SizedBox(height: 16);
  static const SizedBox v20 = SizedBox(height: 20);
  static const SizedBox v24 = SizedBox(height: 24);
  static const SizedBox v32 = SizedBox(height: 32);
  static const SizedBox v48 = SizedBox(height: 48);

  // ── Horizontal Spacing ──
  static const SizedBox h4 = SizedBox(width: 4);
  static const SizedBox h8 = SizedBox(width: 8);
  static const SizedBox h12 = SizedBox(width: 12);
  static const SizedBox h16 = SizedBox(width: 16);
  static const SizedBox h20 = SizedBox(width: 20);
  static const SizedBox h24 = SizedBox(width: 24);
  static const SizedBox h32 = SizedBox(width: 32);
}

/// Pre-built box decorations for the dark theme.
class AppDecorations {
  AppDecorations._();

  /// Standard card with border.
  static BoxDecoration get card => BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
  );

  /// Card with gradient background.
  static BoxDecoration get gradientCard => BoxDecoration(
    gradient: AppColors.cardGradient,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
  );

  /// Card with neon glow effect.
  static BoxDecoration glowCard({Color glowColor = AppColors.accentBlue}) =>
      BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glowColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      );

  /// Surface container.
  static BoxDecoration get surface => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.border),
  );

  /// Elevated surface with shadow.
  static BoxDecoration get elevated => BoxDecoration(
    color: AppColors.elevated,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.3),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
