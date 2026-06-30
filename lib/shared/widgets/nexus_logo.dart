import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The NEXUS HRMS brand mark — a gradient rounded badge containing a
/// "connected nodes" hexagon motif (a nod to *nexus*). Fully painted, so it
/// needs no image assets.
class NexusLogo extends StatelessWidget {
  /// Edge length of the square badge.
  final double size;

  /// Whether to render an outer glow halo.
  final bool glow;

  const NexusLogo({super.key, this.size = 72, this.glow = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  blurRadius: size * 0.4,
                  spreadRadius: -size * 0.08,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(painter: _NexusMarkPainter(), size: Size(size, size)),
    );
  }
}

class _NexusMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.26;

    final nodes = <Offset>[
      for (int i = 0; i < 6; i++)
        Offset(
          center.dx + radius * math.cos((math.pi / 3) * i - math.pi / 2),
          center.dy + radius * math.sin((math.pi / 3) * i - math.pi / 2),
        ),
    ];

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = size.width * 0.028
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Outer hexagon ring.
    final ring = Path()..addPolygon(nodes, true);
    canvas.drawPath(ring, linePaint);

    // Spokes to centre + alternating chords for the "network" feel.
    final spokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = size.width * 0.022
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < nodes.length; i += 2) {
      canvas.drawLine(center, nodes[i], spokePaint);
    }

    // Nodes.
    final nodePaint = Paint()..color = Colors.white;
    for (final n in nodes) {
      canvas.drawCircle(n, size.width * 0.04, nodePaint);
    }

    // Centre node with amber accent ring.
    canvas.drawCircle(
      center,
      size.width * 0.075,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center,
      size.width * 0.075,
      Paint()
        ..color = AppColors.accentAmber
        ..strokeWidth = size.width * 0.022
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Brand lockup: the [NexusLogo] mark beside the "NEXUS / HRMS" wordmark.
class NexusWordmark extends StatelessWidget {
  final double logoSize;
  final bool showTagline;
  final MainAxisAlignment alignment;

  const NexusWordmark({
    super.key,
    this.logoSize = 44,
    this.showTagline = false,
    this.alignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment,
      children: [
        NexusLogo(size: logoSize, glow: false),
        SizedBox(width: logoSize * 0.32),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: Text(
                'NEXUS',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                  fontSize: logoSize * 0.42,
                ),
              ),
            ),
            Text(
              showTagline ? 'Meta Labs Tech' : 'HRMS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textTertiary,
                letterSpacing: showTagline ? 0.5 : 4,
                fontSize: logoSize * 0.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
