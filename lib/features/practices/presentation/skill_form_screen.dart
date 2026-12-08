import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/forms/unsaved_changes.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/skill.dart';
import '../state/skills_provider.dart';

/// Create (`skillId == null`) or edit a skill.
///
/// When [practiceId] is set, the form was opened from a practice page: a new
/// skill is linked to that practice and the user returns to it afterwards.
class SkillFormScreen extends StatelessWidget {
  const SkillFormScreen({super.key, this.skillId, this.practiceId});

  final String? skillId;
  final String? practiceId;

  @override
  Widget build(BuildContext context) {
    final id = skillId;
    if (id == null) return _SkillForm(practiceId: practiceId);

    final provider = context.watch<SkillsProvider>();
    final skill = provider.byId(id);
    if (skill != null) {
      return _SkillForm(initial: skill, practiceId: practiceId);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: 'Мої навички',
          onPressed: () => context.go(AppRoutes.skills),
        ),
        const SizedBox(height: 12),
        if (provider.status == LoadStatus.loading)
          const LoadingView()
        else if (provider.status == LoadStatus.error)
          ErrorView(
            message: provider.error ?? 'Не вдалося завантажити навички.',
            onRetry: provider.load,
          )
        else
          const PageHeader(title: 'Навичку не знайдено'),
      ],
    );
  }
}

class _SkillForm extends StatefulWidget {
  const _SkillForm({this.initial, this.practiceId});

  /// The skill being edited, or `null` when creating a new one.
  final Skill? initial;
  final String? practiceId;

  @override
  State<_SkillForm> createState() => _SkillFormState();
}

class _SkillFormState extends State<_SkillForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title = TextEditingController(
    text: widget.initial?.title,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.initial?.description,
  );

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// The state of saving lives in the provider.
  bool get _loading => context.watch<SkillsProvider>().isSaving;
  String? get _error => context.watch<SkillsProvider>().saveError;

  /// Set right before the form closes after a successful save, so that the
  /// router does not ask about unsaved changes.
  bool _saved = false;
  late final String _initialSnapshot;

  String _snapshot() => [_title.text, _description.text].join('\u241F');

  bool _hasChanges() => !_saved && _snapshot() != _initialSnapshot;

  bool get _isEdit => widget.initial != null;
  bool get _fromPractice => widget.practiceId != null;

  @override
  void initState() {
    super.initState();
    _initialSnapshot = _snapshot();
    UnsavedChanges.register(_hasChanges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SkillsProvider>().clearSaveError();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    UnsavedChanges.unregister(_hasChanges);
    super.dispose();
  }

  /// Where the user goes after saving or cancelling.
  String _returnPath() {
    final practiceId = widget.practiceId;
    if (practiceId != null) return AppRoutes.practiceDetailsPath(practiceId);

    final initial = widget.initial;
    return initial == null ? AppRoutes.skills : AppRoutes.skillPath(initial.id);
  }

  Future<void> _submit() async {
    final skills = context.read<SkillsProvider>();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    final saved = await skills.save(
      existing: widget.initial,
      practiceId: widget.practiceId,
      title: _title.text,
      description: _description.text,
    );
    if (saved == null || !mounted) return;

    _saved = true;
    showInfoSnackBar(context, 'Навичку збережено.');
    context.go(_returnPath());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: _fromPractice ? 'Огляд практики' : 'Мої навички',
          onPressed: () => context.go(
            _fromPractice
                ? AppRoutes.practiceDetailsPath(widget.practiceId!)
                : AppRoutes.skills,
          ),
        ),
        const SizedBox(height: 12),
        PageHeader(title: _isEdit ? 'Редагувати навичку' : 'Додати навичку'),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    label: 'Назва навички *',
                    hint: 'Введіть назву',
                    controller: _title,
                    enabled: !_loading,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: _autovalidate,
                    validator: Validators.requiredText(
                      'Вкажіть назву навички.',
                      maxLength: 80,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Короткий опис досвіду *',
                    hint: 'Опишіть, як ви застосували цю навичку',
                    controller: _description,
                    enabled: !_loading,
                    minLines: 4,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    autovalidateMode: _autovalidate,
                    validator: Validators.requiredText(
                      'Додайте опис вашого досвіду.',
                      maxLength: 500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '* Обов’язкові поля. Для збереження потрібен інтернет.',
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
                        onPressed: _loading
                            ? null
                            : () => context.go(_returnPath()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
