import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A reusable avatar that renders, in order of preference:
///  1. an uploaded photo stored as a base64 data URL (`data:image/...;base64,`)
///  2. a remote image URL (`http(s)://...`)
///  3. the user's initials on a gradient chip (fallback)
///
/// Used everywhere a profile picture appears so a freshly uploaded photo shows
/// up consistently across the app.
class AppAvatar extends StatelessWidget {
  final String? photoUrl;
  final String initials;
  final double size;
  final double borderRadius;
  final Gradient gradient;
  final Color? borderColor;
  final double borderWidth;

  const AppAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    this.size = 48,
    this.borderRadius = 14,
    this.gradient = AppColors.primaryGradient,
    this.borderColor,
    this.borderWidth = 0,
  });

  Uint8List? get _dataUrlBytes {
    final url = photoUrl;
    if (url == null || !url.startsWith('data:image')) return null;
    final comma = url.indexOf(',');
    if (comma == -1) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final bytes = _dataUrlBytes;
    final isNetwork =
        bytes == null &&
        photoUrl != null &&
        (photoUrl!.startsWith('http://') || photoUrl!.startsWith('https://'));

    Widget child;
    if (bytes != null) {
      child = Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    } else if (isNetwork) {
      child = Image.network(
        photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _initialsChip(),
      );
    } else {
      child = _initialsChip();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? AppColors.card,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipRRect(borderRadius: radius, child: child),
    );
  }

  Widget _initialsChip() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: gradient),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
