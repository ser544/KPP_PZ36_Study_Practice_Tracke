import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/practice_task.dart';

/// Drop-down for choosing a task status.
///
/// With `onChanged == null` the control is disabled.
class TaskStatusSelect extends StatelessWidget {
  const TaskStatusSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  final TaskStatus value;
  final ValueChanged<TaskStatus>? onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Статус',
        helperText: helperText,
        enabled: onChanged != null,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskStatus>(
          value: value,
          isDense: true,
          isExpanded: true,
          dropdownColor: Colors.white,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          onChanged: onChanged == null
              ? null
              : (status) {
                  if (status != null) onChanged!(status);
                },
          items: [
            for (final status in TaskStatus.values)
              DropdownMenuItem(value: status, child: Text(status.label)),
          ],
        ),
      ),
    );
  }
}
