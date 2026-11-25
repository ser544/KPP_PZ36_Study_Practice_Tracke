import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/practice_task.dart';

/// Small coloured pill with the task status.
class TaskStatusBadge extends StatelessWidget {
  const TaskStatusBadge({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      TaskStatus.todo => (const Color(0xFFECEEF3), const Color(0xFF4A4F60)),
      TaskStatus.inProgress => (AppColors.primarySoft, AppColors.primary),
      TaskStatus.done => (const Color(0xFFE6F4EA), const Color(0xFF1E6B3A)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
