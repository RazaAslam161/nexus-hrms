import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Branded screen backdrop that mirrors the NEXUS web app: a deep-plum vertical
/// gradient, a faint 40px grid, and soft violet/amber radial glows near the top.
///
/// Wrap a screen's body in this (instead of a flat `AppColors.background`) to
/// give every page the same textured depth the web build has.
class AppBackground extends StatelessWidget {
  final Widget child;

  /// When false, the grid overlay is omitted (useful for dense list screens).
  final bool showGrid;

  const AppBackground({super.key, required this.child, this.showGrid = true});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1230), Color(0xFF16101F), Color(0xFF120D1F)],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _BackdropPainter(showGrid: showGrid),
        child: child,
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final bool showGrid;

  _BackdropPainter({required this.showGrid});

  @override
  void paint(Canvas canvas, Size size) {
    // Top-left violet glow.
    final violet = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.22),
              AppColors.primary.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.1, -40),
              radius: size.width * 0.8,
            ),
          );
    canvas.drawRect(Offset.zero & size, violet);

    // Top-right amber glow.
    final amber = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.accentAmber.withValues(alpha: 0.10),
              AppColors.accentAmber.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 1.0, 20),
              radius: size.width * 0.6,
            ),
          );
    canvas.drawRect(Offset.zero & size, amber);

    if (!showGrid) return;

    // Faint grid that fades out toward the bottom.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.025)
      ..strokeWidth = 1;
    const step = 40.0;
    final fadeHeight = size.height * 0.7;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, fadeHeight), gridPaint);
    }
    for (double y = 0; y <= fadeHeight; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.showGrid != showGrid;
}
