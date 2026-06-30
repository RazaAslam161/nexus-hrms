import 'package:flutter/material.dart';

/// Centralized spacing system for the application to ensure consistency.
class AppSpacing {
  // Common margins/paddings
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 40.0;

  // Specific use cases
  static const double screenPadding = 20.0;
  static const double cardPadding = 16.0;
  static const double borderRadius = 16.0;

  // Edge Insets
  static const EdgeInsets screenEdgeInsets = EdgeInsets.all(screenPadding);
  static const EdgeInsets cardEdgeInsets = EdgeInsets.all(cardPadding);
}
