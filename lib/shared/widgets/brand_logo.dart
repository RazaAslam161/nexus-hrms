import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';

/// Which piece of the MetaLabs Tech brand artwork to render.
enum BrandLogoVariant {
  /// Hex mark + "MetaLabs Tech" wordmark + tagline (compact, horizontal).
  lockup,

  /// Standalone hexagonal brand mark only.
  mark,

  /// Large stacked logo with the tagline (best for splash / login).
  full,
}

/// Screen-aware logo dimensions — keeps artwork proportional on all phones.
class BrandLogoSizing {
  BrandLogoSizing._();

  static double _width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  /// Stacked full logo on splash.
  static double splashFull(BuildContext context) =>
      (_width(context) * 0.34).clamp(52.0, 78.0);

  /// Stacked full logo on login / register headers.
  static double authFull(BuildContext context) =>
      (_width(context) * 0.30).clamp(48.0, 72.0);

  /// Hex mark in dashboard / admin app bar.
  static double headerMark(BuildContext context) =>
      (_width(context) * 0.055).clamp(20.0, 26.0);

  /// Compact horizontal lockup (profile cover, cards).
  static double compactLockup(BuildContext context) =>
      (_width(context) * 0.12).clamp(18.0, 24.0);

  /// Default horizontal lockup.
  static double lockup(BuildContext context) =>
      (_width(context) * 0.18).clamp(24.0, 32.0);
}

/// Renders the official MetaLabs Tech logo (downloaded from metalabstech.com).
///
/// The artwork is deep-violet on transparent, so by default it is placed on a
/// clean light chip — mirroring the web app, which sits the logo on a
/// `bg-white/95` panel so it reads clearly against dark surfaces.
class BrandLogo extends StatelessWidget {
  final BrandLogoVariant variant;
  final double? height;
  final bool onLightChip;
  final EdgeInsetsGeometry? padding;
  final bool glow;

  const BrandLogo({
    super.key,
    this.variant = BrandLogoVariant.lockup,
    this.height,
    this.onLightChip = true,
    this.padding,
    this.glow = true,
  });

  const BrandLogo.mark({
    super.key,
    this.height,
    this.onLightChip = true,
    this.padding,
    this.glow = true,
  }) : variant = BrandLogoVariant.mark;

  const BrandLogo.full({
    super.key,
    this.height,
    this.onLightChip = true,
    this.padding,
    this.glow = true,
  }) : variant = BrandLogoVariant.full;

  String get _asset {
    switch (variant) {
      case BrandLogoVariant.lockup:
        return AssetPaths.brandLogo;
      case BrandLogoVariant.mark:
        return AssetPaths.brandMark;
      case BrandLogoVariant.full:
        return AssetPaths.brandLogoFull;
    }
  }

  double _resolveHeight(BuildContext context) {
    if (height != null) return height!;
    switch (variant) {
      case BrandLogoVariant.full:
        return BrandLogoSizing.authFull(context);
      case BrandLogoVariant.mark:
        return BrandLogoSizing.headerMark(context);
      case BrandLogoVariant.lockup:
        return BrandLogoSizing.lockup(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedHeight = _resolveHeight(context);

    final image = Image.asset(
      _asset,
      height: resolvedHeight,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (!onLightChip) return image;

    final isMark = variant == BrandLogoVariant.mark;
    final radius = isMark ? resolvedHeight * 0.28 : resolvedHeight * 0.36;
    final resolvedPadding =
        padding ??
        EdgeInsets.symmetric(
          horizontal: isMark ? resolvedHeight * 0.10 : resolvedHeight * 0.22,
          vertical: isMark ? resolvedHeight * 0.10 : resolvedHeight * 0.14,
        );

    return Container(
      padding: resolvedPadding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 18,
                  spreadRadius: -6,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: image,
    );
  }
}

/// Catchy entrance animation for the splash-screen logo.
class AnimatedSplashBrandLogo extends StatelessWidget {
  final Animation<double> scale;
  final Animation<double> rotation;
  final Animation<double> opacity;
  final Animation<double> glow;

  const AnimatedSplashBrandLogo({
    super.key,
    required this.scale,
    required this.rotation,
    required this.opacity,
    required this.glow,
  });

  @override
  Widget build(BuildContext context) {
    final logoHeight = BrandLogoSizing.splashFull(context);

    return AnimatedBuilder(
      animation: Listenable.merge([scale, rotation, opacity, glow]),
      builder: (context, child) {
        return Opacity(
          opacity: opacity.value,
          child: Transform.rotate(
            angle: rotation.value,
            child: Transform.scale(
              scale: scale.value,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(logoHeight * 0.36),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: 0.18 + glow.value * 0.22,
                      ),
                      blurRadius: 24 + glow.value * 16,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: BrandLogo.full(height: logoHeight, glow: false),
    );
  }
}
