import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/greeting_utils.dart';
import '../../../shared/widgets/custom_button.dart';
import 'providers/waiting_room_provider.dart';

// Re-export ButtonType for convenience
export '../../../shared/widgets/custom_button.dart' show ButtonType;

class WaitingRoomScreen extends StatefulWidget {
  final String appointmentId;

  const WaitingRoomScreen({super.key, required this.appointmentId});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _joinWaitingRoom();
    });
  }

  void _joinWaitingRoom() {
    final provider = Provider.of<WaitingRoomProvider>(context, listen: false);
    provider.joinWaitingRoom(widget.appointmentId);
  }

  void _leaveWaitingRoom() async {
    final provider = Provider.of<WaitingRoomProvider>(context, listen: false);
    await provider.leaveWaitingRoom();
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waiting Room'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _showLeaveConfirmation(context),
        ),
      ),
      body: Consumer<WaitingRoomProvider>(
        builder: (context, provider, child) {
          return _buildContent(provider);
        },
      ),
    );
  }

  Widget _buildContent(WaitingRoomProvider provider) {
    switch (provider.status) {
      case WaitingRoomStatus.loading:
        return _buildLoadingState();
      case WaitingRoomStatus.waiting:
        return _buildWaitingState(provider);
      case WaitingRoomStatus.providerReady:
        return _buildProviderReadyState(provider);
      case WaitingRoomStatus.inSession:
        return _buildInSessionState(provider);
      case WaitingRoomStatus.error:
        return _buildErrorState(provider);
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 24),
          Text(
            'Joining waiting room...',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray600),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingState(WaitingRoomProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // Animated waiting icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 2),
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.8 + (0.2 * value),
                child: child,
              );
            },
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_top,
                size: 60,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Checked in message
          Text(
            'You\'re checked in!',
            style: AppTextStyles.h3.copyWith(color: AppColors.primary),
          ),

          const SizedBox(height: 12),

          Text(
            'Your provider will join shortly',
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.gray600),
          ),

          const SizedBox(height: 40),

          // Waiting time card
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Waiting Time',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.waitingTimeFormatted,
                    style: AppTextStyles.h2.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Appointment info
          if (provider.appointment != null)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appointment Details', style: AppTextStyles.h5),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.access_time,
                      GreetingUtils.getFormattedDateTime(
                          provider.appointment!.scheduledAt),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.person,
                      provider.appointment!.provider?.fullName ??
                          'Your Provider',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.medical_services,
                      provider.appointment!.serviceType.isNotEmpty
                          ? provider.appointment!.serviceType
                          : 'Individual Session',
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Tips while waiting
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Text('While you wait', style: AppTextStyles.h5),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTip('Take a few deep breaths to relax'),
                  _buildTip('Think about topics you\'d like to discuss'),
                  _buildTip('Ensure you\'re in a quiet, private space'),
                  _buildTip('Check your audio and video settings'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Leave button
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'Leave Waiting Room',
              type: ButtonType.outlined,
              onPressed: () => _showLeaveConfirmation(context),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProviderReadyState(WaitingRoomProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 60,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Your provider is ready!',
              style: AppTextStyles.h3.copyWith(color: AppColors.success),
            ),
            const SizedBox(height: 12),
            Text(
              'Connecting you now...',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.gray600),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildInSessionState(WaitingRoomProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.videocam,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Session Started',
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: 12),
            if (provider.appointment?.meetingLink != null) ...[
              Text(
                'Opening your session...',
                style:
                    AppTextStyles.bodyLarge.copyWith(color: AppColors.gray600),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Join Session',
                onPressed: () {
                  // TODO: Open meeting link
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(WaitingRoomProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 24),
            Text(
              'Something went wrong',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 12),
            Text(
              provider.error ?? 'Unable to join waiting room',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Try Again',
              onPressed: _joinWaitingRoom,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/home'),
              child: Text(
                'Go Home',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, size: 16, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.gray600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLeaveConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Waiting Room?'),
        content: const Text(
          'Are you sure you want to leave? You\'ll need to check in again when you return.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _leaveWaitingRoom();
            },
            child: Text(
              'Leave',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
