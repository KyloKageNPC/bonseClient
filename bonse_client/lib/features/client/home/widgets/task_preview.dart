import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/text_styles.dart';
import '../../../../core/models/task_document.dart';
import '../../../../core/utils/greeting_utils.dart';

class TaskPreview extends StatelessWidget {
  final List<Task> tasks;
  final int totalPendingCount;
  final bool isLoading;
  final Function(String taskId)? onCompleteTask;

  const TaskPreview({
    super.key,
    required this.tasks,
    required this.totalPendingCount,
    this.isLoading = false,
    this.onCompleteTask,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingState();
    }

    if (tasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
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
                    Icon(Icons.task_alt, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Your Tasks', style: AppTextStyles.h5),
                    if (totalPendingCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$totalPendingCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                TextButton(
                  onPressed: () => context.push('/tasks'),
                  child: Text(
                    'View All',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Task list
            ...tasks.map((task) => _TaskItem(
                  task: task,
                  onComplete: onCompleteTask != null
                      ? () => onCompleteTask!(task.id)
                      : null,
                )),
          ],
        ),
      ),
    );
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
                Icon(Icons.task_alt, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text('Your Tasks', style: AppTextStyles.h5),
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
}

class _TaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onComplete;

  const _TaskItem({
    required this.task,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOverdue
            ? AppColors.error.withValues(alpha: 0.05)
            : AppColors.gray100,
        borderRadius: BorderRadius.circular(8),
        border: isOverdue
            ? Border.all(color: AppColors.error.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        children: [
          // Checkbox
          GestureDetector(
            onTap: onComplete,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isOverdue ? AppColors.error : AppColors.primary,
                  width: 2,
                ),
              ),
              child: task.status == TaskStatus.completed
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.primary,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),

          // Task details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                    decoration: task.status == TaskStatus.completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.dueDate != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 12,
                        color: isOverdue ? AppColors.error : AppColors.gray500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isOverdue
                            ? 'Overdue'
                            : 'Due ${GreetingUtils.getFormattedDate(task.dueDate!)}',
                        style: AppTextStyles.caption.copyWith(
                          color:
                              isOverdue ? AppColors.error : AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Provider name
          if (task.providerName != null)
            Text(
              task.providerName!,
              style: AppTextStyles.caption.copyWith(color: AppColors.gray500),
            ),
        ],
      ),
    );
  }
}
