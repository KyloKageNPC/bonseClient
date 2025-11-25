import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final StatusBadgeType type;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.text,
    required this.type,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: _getTextColor(),
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (type) {
      case StatusBadgeType.today:
        return AppColors.success.withValues(alpha: 0.15);
      case StatusBadgeType.checkIn:
        return AppColors.primary.withValues(alpha: 0.15);
      case StatusBadgeType.upcoming:
        return AppColors.info.withValues(alpha: 0.15);
      case StatusBadgeType.tomorrow:
        return AppColors.warning.withValues(alpha: 0.15);
      case StatusBadgeType.inProgress:
        return AppColors.primary.withValues(alpha: 0.15);
      case StatusBadgeType.completed:
        return AppColors.success.withValues(alpha: 0.15);
      case StatusBadgeType.overdue:
        return AppColors.error.withValues(alpha: 0.15);
      case StatusBadgeType.pending:
        return AppColors.gray200;
    }
  }

  Color _getTextColor() {
    switch (type) {
      case StatusBadgeType.today:
        return AppColors.success;
      case StatusBadgeType.checkIn:
        return AppColors.primary;
      case StatusBadgeType.upcoming:
        return AppColors.info;
      case StatusBadgeType.tomorrow:
        return AppColors.warning;
      case StatusBadgeType.inProgress:
        return AppColors.primary;
      case StatusBadgeType.completed:
        return AppColors.success;
      case StatusBadgeType.overdue:
        return AppColors.error;
      case StatusBadgeType.pending:
        return AppColors.gray600;
    }
  }
}

enum StatusBadgeType {
  today,
  checkIn,
  upcoming,
  tomorrow,
  inProgress,
  completed,
  overdue,
  pending,
}

// Helper to get badge type from appointment time
StatusBadgeType getStatusBadgeTypeFromTime(DateTime appointmentTime) {
  final now = DateTime.now();
  final difference = appointmentTime.difference(now);

  // Check if appointment is today
  if (appointmentTime.year == now.year &&
      appointmentTime.month == now.month &&
      appointmentTime.day == now.day) {
    // Within 30 minutes
    if (difference.inMinutes <= 30 && difference.inMinutes >= 0) {
      return StatusBadgeType.checkIn;
    }
    return StatusBadgeType.today;
  }

  // Check if appointment is tomorrow
  final tomorrow = now.add(const Duration(days: 1));
  if (appointmentTime.year == tomorrow.year &&
      appointmentTime.month == tomorrow.month &&
      appointmentTime.day == tomorrow.day) {
    return StatusBadgeType.tomorrow;
  }

  return StatusBadgeType.upcoming;
}
