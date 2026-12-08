import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice.dart';
import '../data/models/practice_task.dart';
import '../state/tasks_provider.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';
import 'widgets/task_list_tile.dart';

/// "Завдання" tab: all tasks of a practice with a status filter.
class PracticeTasksScreen extends StatefulWidget {
  const PracticeTasksScreen({super.key, required this.practiceId});

  final String practiceId;

  @override
  State<PracticeTasksScreen> createState() => _PracticeTasksScreenState();
}

class _PracticeTasksScreenState extends State<PracticeTasksScreen> {
  /// Selected status filter; `null` means "all".
  TaskStatus? _filter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TasksProvider>().load(widget.practiceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        return PracticeSectionLayout(
          practice: practice,
          current: PracticeTab.tasks,
          backLabel: 'Огляд практики',
          onBack: () => context.go(AppRoutes.practiceDetailsPath(practice.id)),
          title: 'Завдання',
          subtitle: 'Плануйте роботу та оновлюйте статус виконання.',
          action: PrimaryButton(
            label: 'Додати завдання',
            icon: Icons.add,
            onPressed: () =>
                context.go(AppRoutes.practiceTaskNewPath(practice.id)),
          ),
          child: _buildBody(context, practice),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, Practice practice) {
    return Consumer<TasksProvider>(
      builder: (context, provider, _) {
        final status = provider.statusOf(practice.id);
        if (status == LoadStatus.loading) return const LoadingView();
        if (status == LoadStatus.error) {
          return ErrorView(
            message:
                provider.errorOf(practice.id) ??
                'Не вдалося завантажити завдання.',
            onRetry: () => provider.load(practice.id),
          );
        }

        final all = provider.tasksOf(practice.id);
        final visible = _filter == null
            ? all
            : all.where((t) => t.status == _filter).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusFilter(
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            if (all.isEmpty)
              const _EmptyCard(text: 'У цій практиці ще немає завдань.')
            else if (visible.isEmpty)
              const _EmptyCard(text: 'Немає завдань із таким статусом.')
            else
              _TasksTable(
                tasks: visible,
                onOpen: (task) => context.go(
                  AppRoutes.practiceTaskPath(practice.id, task.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final TaskStatus? selected;
  final ValueChanged<TaskStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 4),
          child: Text(
            'Статус:',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        _chip('Усі', selected == null, () => onSelected(null)),
        for (final status in TaskStatus.values)
          _chip(status.label, selected == status, () => onSelected(status)),
      ],
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: true,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontSize: 12,
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
      ),
      backgroundColor: Colors.white,
      selectedColor: AppColors.primarySoft,
      checkmarkColor: AppColors.primary,
      side: BorderSide(
        color: isSelected ? AppColors.primarySoft : AppColors.border,
      ),
    );
  }
}

/// Tasks table built with a lazy `ListView.separated`. It sits inside the
/// page scroll, so it does not scroll by itself.
class _TasksTable extends StatelessWidget {
  const _TasksTable({required this.tasks, required this.onOpen});

  final List<PracticeTask> tasks;
  final ValueChanged<PracticeTask> onOpen;

  @override
  Widget build(BuildContext context) {
    const divider = Divider(height: 1, thickness: 1, color: AppColors.divider);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const TaskTableHeader(),
          divider,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tasks.length,
            separatorBuilder: (_, _) => divider,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return TaskListTile(task: task, onTap: () => onOpen(task));
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }
}
