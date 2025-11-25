import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/text_styles.dart';
import '../../../../core/models/session_summary.dart';
import '../../../../core/utils/greeting_utils.dart';

class SessionSummaryCard extends StatelessWidget {
  final SessionSummary? summary;
  final bool isLoading;

  const SessionSummaryCard({
    super.key,
    this.summary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingState();
    }

    if (summary == null) {
      return const SizedBox.shrink();
    }

    return _buildSummaryCard(context);
  }

  Widget _buildLoadingState() {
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
                Icon(Icons.history, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text('Last Session', style: AppTextStyles.h5),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push('/session/${summary!.id}');
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text('Last Session', style: AppTextStyles.h5),
                    ],
                  ),
                  Icon(Icons.chevron_right, color: AppColors.gray400),
                ],
              ),
              const SizedBox(height: 12),

              // Date and provider
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.gray100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 16, color: AppColors.gray600),
                        const SizedBox(width: 8),
                        Text(
                          GreetingUtils.getFormattedDate(summary!.date),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (summary!.providerName != null) ...[
                          const SizedBox(width: 16),
                          Icon(Icons.person, size: 16, color: AppColors.gray600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              summary!.providerName!,
                              style: AppTextStyles.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Tasks summary
              if (summary!.tasks.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.task_alt, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${summary!.completedTaskCount}/${summary!.tasks.length} tasks completed',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                  ],
                ),
              ],

              // Notes preview
              if (summary!.notesSummary != null &&
                  summary!.notesSummary!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  summary!.notesSummary!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.gray600,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Next steps
              if (summary!.nextSteps != null &&
                  summary!.nextSteps!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_forward,
                          size: 14, color: AppColors.info),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Next: ${summary!.nextSteps}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.info,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
