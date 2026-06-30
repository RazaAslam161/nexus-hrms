import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Animated status badge for attendance, leave, and other status indicators.
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
        ),
      ),
    );
  }

  Color get _backgroundColor {
    switch (type) {
      case StatusType.success:
        return AppColors.successBg;
      case StatusType.warning:
        return AppColors.warningBg;
      case StatusType.error:
        return AppColors.errorBg;
      case StatusType.info:
        return AppColors.infoBg;
      case StatusType.neutral:
        return AppColors.surface;
    }
  }

  Color get _textColor {
    switch (type) {
      case StatusType.success:
        return AppColors.success;
      case StatusType.warning:
        return AppColors.warning;
      case StatusType.error:
        return AppColors.error;
      case StatusType.info:
        return AppColors.accentBlue;
      case StatusType.neutral:
        return AppColors.textSecondary;
    }
  }

  Color get _borderColor {
    switch (type) {
      case StatusType.success:
        return AppColors.success.withValues(alpha: 0.2);
      case StatusType.warning:
        return AppColors.warning.withValues(alpha: 0.2);
      case StatusType.error:
        return AppColors.error.withValues(alpha: 0.2);
      case StatusType.info:
        return AppColors.accentBlue.withValues(alpha: 0.2);
      case StatusType.neutral:
        return AppColors.border;
    }
  }
}

enum StatusType { success, warning, error, info, neutral }
