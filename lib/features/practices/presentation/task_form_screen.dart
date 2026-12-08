import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/forms/unsaved_changes.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice.dart';
import '../data/models/practice_task.dart';
import '../state/tasks_provider.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';
import 'widgets/task_status_select.dart';

/// Create (`taskId == null`) or edit a task.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.practiceId, this.taskId});

  final String practiceId;
  final String? taskId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  @override
  void initState() {
    super.initState();
    // When editing, the task may not be loaded yet (page opened directly).
    if (widget.taskId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<TasksProvider>().load(widget.practiceId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        final taskId = widget.taskId;
        if (taskId == null) return _TaskForm(practice: practice);

        final tasks = context.watch<TasksProvider>();
        final task = tasks.byId(practice.id, taskId);
        if (task != null) {
          return _TaskForm(practice: practice, initial: task);
        }

        final status = tasks.statusOf(practice.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackLink(
              label: 'Завдання практики',
              onPressed: () =>
                  context.go(AppRoutes.practiceTasksPath(practice.id)),
            ),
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
      },
    );
  }
}

class _TaskForm extends StatefulWidget {
  const _TaskForm({required this.practice, this.initial});

  final Practice practice;

  /// The task being edited, or `null` when creating a new one.
  final PracticeTask? initial;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title = TextEditingController(
    text: widget.initial?.title,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.initial?.description,
  );
  late TaskStatus _status = widget.initial?.status ?? TaskStatus.todo;

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// The state of saving lives in the provider.
  bool get _loading => context.watch<TasksProvider>().isSaving;
  String? get _error => context.watch<TasksProvider>().saveError;

  /// Set right before the form closes after a successful save, so that the
  /// router does not ask about unsaved changes.
  bool _saved = false;
  late final String _initialSnapshot;

  String _snapshot() =>
      [_title.text, _description.text, _status.name].join('\u241F');

  bool _hasChanges() => !_saved && _snapshot() != _initialSnapshot;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _initialSnapshot = _snapshot();
    UnsavedChanges.register(_hasChanges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TasksProvider>().clearSaveError();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    UnsavedChanges.unregister(_hasChanges);
    super.dispose();
  }

  void _cancel() {
    final initial = widget.initial;
    context.go(
      initial == null
          ? AppRoutes.practiceTasksPath(widget.practice.id)
          : AppRoutes.practiceTaskPath(widget.practice.id, initial.id),
    );
  }

  Future<void> _submit() async {
    final tasks = context.read<TasksProvider>();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    final initial = widget.initial;
    final practiceId = widget.practice.id;
    final saved = await tasks.save(
      existing: initial,
      practiceId: practiceId,
      title: _title.text,
      description: _description.text,
      status: _status,
    );
    if (saved == null || !mounted) return;

    _saved = true;
    showInfoSnackBar(context, 'Завдання збережено.');
    context.go(
      initial == null
          ? AppRoutes.practiceTasksPath(practiceId)
          : AppRoutes.practiceTaskPath(practiceId, initial.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PracticeSectionLayout(
      practice: widget.practice,
      current: PracticeTab.tasks,
      backLabel: 'Завдання практики',
      onBack: _cancel,
      title: _isEdit ? 'Редагувати завдання' : 'Додати завдання',
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    label: 'Назва завдання *',
                    hint: 'Введіть назву',
                    controller: _title,
                    enabled: !_loading,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: _autovalidate,
                    validator: Validators.requiredText(
                      'Вкажіть назву завдання.',
                      maxLength: 120,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Детальний опис',
                    controller: _description,
                    enabled: !_loading,
                    minLines: 4,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    autovalidateMode: _autovalidate,
                    validator: Validators.optionalText(maxLength: 1000),
                  ),
                  const SizedBox(height: 16),
                  TaskStatusSelect(
                    value: _status,
                    // A new task always starts as "todo".
                    onChanged: _loading || !_isEdit
                        ? null
                        : (status) => setState(() => _status = status),
                    helperText: _isEdit
                        ? null
                        : 'Початковий статус нового завдання — «До виконання».',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '* Обов’язкове поле. Для збереження потрібен інтернет.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    FormMessage(text: _error!),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      PrimaryButton(
                        label: 'Зберегти',
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(width: 12),
                      TextLinkButton(
                        label: 'Скасувати',
                        onPressed: _loading ? null : _cancel,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
