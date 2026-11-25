import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/practice_task.dart';
import 'task_status_badge.dart';

const double _statusColumnWidth = 160;
const double _chevronWidth = 32;

/// Header row of the tasks table.
class TaskTableHeader extends StatelessWidget {
  const TaskTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: AppColors.textSecondary,
    );

    return Container(
      color: AppColors.surfaceTint,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: const Row(
        children: [
          Expanded(child: Text('НАЗВА ЗАВДАННЯ', style: style)),
          SizedBox(
            width: _statusColumnWidth,
            child: Text('СТАТУС', style: style),
          ),
          SizedBox(width: _chevronWidth),
        ],
      ),
    );
  }
}

/// One row of the tasks table.
class TaskListTile extends StatelessWidget {
  const TaskListTile({super.key, required this.task, required this.onTap});

  final PracticeTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(
              width: _statusColumnWidth,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TaskStatusBadge(status: task.status),
              ),
            ),
            const SizedBox(
              width: _chevronWidth,
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.primaryMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
