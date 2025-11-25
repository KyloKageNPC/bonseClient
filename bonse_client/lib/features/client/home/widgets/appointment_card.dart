import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/text_styles.dart';
import '../../../../core/models/appointment.dart';
import '../../../../core/utils/greeting_utils.dart';
import '../../../../shared/widgets/custom_button.dart';
import 'status_badge.dart';

// Re-export ButtonType for convenience
export '../../../../shared/widgets/custom_button.dart' show ButtonType;

class AppointmentCard extends StatefulWidget {
  final Appointment? appointment;
  final VoidCallback? onJoinWaitingRoom;
  final VoidCallback? onBookAppointment;

  const AppointmentCard({
    super.key,
    this.appointment,
    this.onJoinWaitingRoom,
    this.onBookAppointment,
  });

  @override
  State<AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<AppointmentCard> {
  Timer? _countdownTimer;
  String _countdownText = '';

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _startCountdownTimer();
  }

  @override
  void didUpdateWidget(AppointmentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appointment != widget.appointment) {
      _updateCountdown();
    }
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (widget.appointment != null) {
      setState(() {
        _countdownText =
            GreetingUtils.getCountdownText(widget.appointment!.scheduledAt);
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appointment == null) {
      return _buildEmptyCard(context);
    }

    return _buildAppointmentCard(context);
  }

  Widget _buildEmptyCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text('Next Appointment', style: AppTextStyles.h5),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_busy, color: AppColors.gray400, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No upcoming appointments',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Book a session with your provider',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.gray500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Book Appointment',
                onPressed: widget.onBookAppointment ??
                    () => context.push('/bookings'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(BuildContext context) {
    final appointment = widget.appointment!;
    final badgeType = getStatusBadgeTypeFromTime(appointment.scheduledAt);
    final badgeText = GreetingUtils.getStatusBadgeText(appointment.scheduledAt);
    final showJoinButton =
        GreetingUtils.shouldShowJoinButton(appointment.scheduledAt);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text('Next Appointment', style: AppTextStyles.h5),
                  ],
                ),
                StatusBadge(text: badgeText, type: badgeType),
              ],
            ),
            const SizedBox(height: 16),

            // Appointment details container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  // Date and Time
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        GreetingUtils.getFormattedDateTime(
                            appointment.scheduledAt),
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Provider
                  Row(
                    children: [
                      Icon(Icons.person, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appointment.provider?.fullName ?? 'Your Provider',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Service type
                  Row(
                    children: [
                      Icon(Icons.medical_services,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        appointment.serviceType.isNotEmpty
                            ? appointment.serviceType
                            : 'Individual Session',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Countdown
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: badgeType == StatusBadgeType.checkIn
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.gray100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: badgeType == StatusBadgeType.checkIn
                        ? AppColors.primary
                        : AppColors.gray600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _countdownText,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: badgeType == StatusBadgeType.checkIn
                          ? AppColors.primary
                          : AppColors.gray600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Action button
            SizedBox(
              width: double.infinity,
              child: showJoinButton
                  ? CustomButton(
                      text: 'Join Waiting Room',
                      onPressed: widget.onJoinWaitingRoom ??
                          () =>
                              context.push('/waiting-room/${appointment.id}'),
                    )
                  : CustomButton(
                      text: 'View Details',
                      type: ButtonType.outlined,
                      onPressed: () {
                        // TODO: Navigate to appointment details
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
