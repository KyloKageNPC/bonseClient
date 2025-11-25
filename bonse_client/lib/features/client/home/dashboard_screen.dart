import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/greeting_utils.dart';
import '../../client/bookings/providers/appointment_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/wellness_provider.dart';
import 'providers/session_provider.dart';
import 'widgets/appointment_card.dart';
import 'widgets/wellness_carousel.dart';
import 'widgets/session_summary_card.dart';
import 'widgets/task_preview.dart';
import 'widgets/quick_actions.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  void _initializeProviders() {
    final dashboardProvider =
        Provider.of<DashboardProvider>(context, listen: false);
    final appointmentProvider =
        Provider.of<AppointmentProvider>(context, listen: false);
    final wellnessProvider =
        Provider.of<WellnessProvider>(context, listen: false);
    final sessionProvider =
        Provider.of<SessionProvider>(context, listen: false);

    dashboardProvider.initialize();
    appointmentProvider.initialize();
    wellnessProvider.loadContent();
    sessionProvider.initialize();
  }

  Future<void> _onRefresh() async {
    final dashboardProvider =
        Provider.of<DashboardProvider>(context, listen: false);
    final appointmentProvider =
        Provider.of<AppointmentProvider>(context, listen: false);
    final wellnessProvider =
        Provider.of<WellnessProvider>(context, listen: false);
    final sessionProvider =
        Provider.of<SessionProvider>(context, listen: false);

    await Future.wait([
      dashboardProvider.refresh(),
      appointmentProvider.refresh(),
      wellnessProvider.refresh(),
      sessionProvider.refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personalized greeting
              _buildGreeting(),
              const SizedBox(height: 20),

              // Next appointment card
              _buildAppointmentSection(),
              const SizedBox(height: 16),

              // Quick actions
              const QuickActions(),
              const SizedBox(height: 20),

              // Wellness tips carousel
              _buildWellnessSection(),
              const SizedBox(height: 20),

              // Last session summary
              _buildSessionSection(),
              const SizedBox(height: 20),

              // Task preview
              _buildTaskSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Text(
            'Loading...',
            style: AppTextStyles.h3.copyWith(color: AppColors.gray400),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              GreetingUtils.getPersonalizedGreeting(provider.firstName),
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: 4),
            Text(
              'How are you feeling today?',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAppointmentSection() {
    return Consumer<AppointmentProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          );
        }

        if (provider.error != null) {
          return Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.error_outline, color: AppColors.error, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load appointments',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      provider.clearError();
                      provider.refresh();
                    },
                    child: Text(
                      'Retry',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return AppointmentCard(
          appointment: provider.nextAppointment,
          onJoinWaitingRoom: provider.nextAppointment != null
              ? () {
                  context.push('/waiting-room/${provider.nextAppointment!.id}');
                }
              : null,
          onBookAppointment: () => context.push('/bookings'),
        );
      },
    );
  }

  Widget _buildWellnessSection() {
    return Consumer<WellnessProvider>(
      builder: (context, provider, child) {
        if (provider.error != null && provider.content.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Wellness Tips', style: AppTextStyles.h4),
              const SizedBox(height: 12),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline,
                          color: AppColors.error, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        'Failed to load wellness content',
                        style: AppTextStyles.bodySmall,
                      ),
                      TextButton(
                        onPressed: () {
                          provider.clearError();
                          provider.refresh();
                        },
                        child: Text(
                          'Retry',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return WellnessCarousel(
          content: provider.content,
          isLoading: provider.isLoading,
        );
      },
    );
  }

  Widget _buildSessionSection() {
    return Consumer<SessionProvider>(
      builder: (context, provider, child) {
        if (!provider.hasLatestSession && !provider.isLoading) {
          return const SizedBox.shrink();
        }

        return SessionSummaryCard(
          summary: provider.latestSummary,
          isLoading: provider.isLoading,
        );
      },
    );
  }

  Widget _buildTaskSection() {
    return Consumer<SessionProvider>(
      builder: (context, provider, child) {
        if (!provider.hasPendingTasks && !provider.isLoading) {
          return const SizedBox.shrink();
        }

        return TaskPreview(
          tasks: provider.urgentTasks,
          totalPendingCount: provider.pendingTaskCount,
          isLoading: provider.isLoading,
          onCompleteTask: (taskId) async {
            try {
              await provider.completeTask(taskId);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Task completed!'),
                  duration: Duration(seconds: 2),
                ),
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to complete task: $e'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        );
      },
    );
  }
}
