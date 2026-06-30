import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// A premium loading indicator with optional message.
class AppLoadingIndicator extends StatelessWidget {
  final String? message;
  final double size;
  final Color color;

  const AppLoadingIndicator({
    super.key,
    this.message,
    this.size = 40,
    this.color = AppColors.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen loading overlay.
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: AppColors.overlay,
            child: const AppLoadingIndicator(message: 'Please wait...'),
          ),
      ],
    );
  }
}
