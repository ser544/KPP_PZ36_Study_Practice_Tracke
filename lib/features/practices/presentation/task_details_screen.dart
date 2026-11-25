import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice_task.dart';
import '../state/failure_message.dart';
import '../state/tasks_provider.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';
import 'widgets/task_status_select.dart';

/// Task details with a drop-down for changing the status.
class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.practiceId,
    required this.taskId,
  });

  final String practiceId;
  final String taskId;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  bool _savingStatus = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TasksProvider>().load(widget.practiceId);
    });
  }

  void _backToList() =>
      context.go(AppRoutes.practiceTasksPath(widget.practiceId));

  Future<void> _changeStatus(PracticeTask task, TaskStatus status) async {
    if (status == task.status) return;

    final tasks = context.read<TasksProvider>();
    setState(() => _savingStatus = true);
    try {
      await tasks.update(task.copyWith(status: status));
      if (mounted) showInfoSnackBar(context, 'Статус завдання оновлено.');
    } catch (error) {
      if (mounted) {
        showInfoSnackBar(
          context,
          failureMessage(error, fallback: 'Не вдалося змінити статус.'),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStatus = false);
    }
  }

  Future<void> _delete(PracticeTask task) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити завдання?',
      message:
          'Завдання «${task.title}» буде видалено. '
          'Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final tasks = context.read<TasksProvider>();
    setState(() => _deleting = true);
    try {
      await tasks.delete(task);
      if (!mounted) return;
      showInfoSnackBar(context, 'Завдання видалено.');
      _backToList();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showInfoSnackBar(
        context,
        failureMessage(error, fallback: 'Не вдалося видалити завдання.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_deleting) return const LoadingView();

    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        final tasks = context.watch<TasksProvider>();
        final task = tasks.byId(practice.id, widget.taskId);

        if (task == null) {
          final status = tasks.statusOf(practice.id);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackLink(label: 'Завдання практики', onPressed: _backToList),
              const SizedBox(height: 12),
              if (status == LoadStatus.loading)
                const LoadingView()
              else if (status == LoadStatus.error)
                ErrorView(
                  message:
                      tasks.errorOf(practice.id) ??
                      'Не вдалося завантажити завдання.',
                  onRetry: () => tasks.load(practice.id),
                )
              else
                const PageHeader(title: 'Завдання не знайдено'),
            ],
          );
        }

        return PracticeSectionLayout(
          practice: practice,
          current: PracticeTab.tasks,
          backLabel: 'Завдання практики',
          onBack: _backToList,
          title: 'Деталі завдання',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () => context.go(
                  AppRoutes.practiceTaskEditPath(practice.id, task.id),
                ),
              ),
              const SizedBox(width: 8),
              TextLinkButton(
                label: 'Видалити',
                icon: Icons.delete_outline,
                destructive: true,
                onPressed: () => _delete(task),
              ),
            ],
          ),
          child: _buildCard(task),
        );
      },
    );
  }

  Widget _buildCard(PracticeTask task) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ДЕТАЛЬНИЙ ОПИС',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                task.description.isEmpty ? 'Опис відсутній.' : task.description,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Статус завдання',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Оберіть поточний стан',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: TaskStatusSelect(
                      value: task.status,
                      onChanged: _savingStatus
                          ? null
                          : (status) => _changeStatus(task, status),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
