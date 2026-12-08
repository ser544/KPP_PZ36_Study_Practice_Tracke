import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/forms/unsaved_changes.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice.dart';
import '../state/practices_provider.dart';

/// Create (`practiceId == null`) or edit a practice.
///
/// This widget only finds the practice to edit; the form itself is
/// [_PracticeForm], so its controllers are filled once in `initState`.
class PracticeFormScreen extends StatelessWidget {
  const PracticeFormScreen({super.key, this.practiceId});

  final String? practiceId;

  @override
  Widget build(BuildContext context) {
    final id = practiceId;
    if (id == null) return const _PracticeForm();

    final practices = context.watch<PracticesProvider>();
    final practice = practices.byId(id);
    if (practice != null) return _PracticeForm(initial: practice);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: 'Усі практики',
          onPressed: () => context.go(AppRoutes.practices),
        ),
        const SizedBox(height: 12),
        if (practices.status == LoadStatus.loading)
          const LoadingView()
        else if (practices.status == LoadStatus.error)
          ErrorView(
            message: practices.error ?? 'Не вдалося завантажити практику.',
            onRetry: practices.load,
          )
        else
          const PageHeader(title: 'Практику не знайдено'),
      ],
    );
  }
}

String _dateText(DateTime? date) => date == null ? '' : formatDate(date);

class _PracticeForm extends StatefulWidget {
  const _PracticeForm({this.initial});

  /// The practice being edited, or `null` when creating a new one.
  final Practice? initial;

  @override
  State<_PracticeForm> createState() => _PracticeFormState();
}

class _PracticeFormState extends State<_PracticeForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title = TextEditingController(
    text: widget.initial?.title,
  );
  late final TextEditingController _organization = TextEditingController(
    text: widget.initial?.organization,
  );
  late final TextEditingController _start = TextEditingController(
    text: _dateText(widget.initial?.startDate),
  );
  late final TextEditingController _end = TextEditingController(
    text: _dateText(widget.initial?.endDate),
  );

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// The state of saving lives in the provider.
  bool get _loading => context.watch<PracticesProvider>().isSaving;
  String? get _error => context.watch<PracticesProvider>().saveError;

  /// Set right before the form closes after a successful save, so that the
  /// router does not ask about unsaved changes.
  bool _saved = false;
  late final String _initialSnapshot;

  String _snapshot() =>
      [_title.text, _organization.text, _start.text, _end.text].join('\u241F');

  bool _hasChanges() => !_saved && _snapshot() != _initialSnapshot;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _initialSnapshot = _snapshot();
    UnsavedChanges.register(_hasChanges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PracticesProvider>().clearSaveError();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _organization.dispose();
    _start.dispose();
    _end.dispose();
    UnsavedChanges.unregister(_hasChanges);
    super.dispose();
  }

  void _cancel() {
    final initial = widget.initial;
    context.go(
      initial == null
          ? AppRoutes.practices
          : AppRoutes.practiceDetailsPath(initial.id),
    );
  }

  Future<void> _submit() async {
    final practices = context.read<PracticesProvider>();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    // The validators guarantee that both dates can be parsed.
    final saved = await practices.save(
      existing: widget.initial,
      title: _title.text,
      organization: _organization.text,
      startDate: parseDate(_start.text)!,
      endDate: parseDate(_end.text)!,
    );
    if (saved == null || !mounted) return;

    _saved = true;
    showInfoSnackBar(context, 'Практику збережено.');
    context.go(AppRoutes.practiceDetailsPath(saved.id));
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.initial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: initial == null ? 'Усі практики' : initial.title,
          onPressed: _cancel,
        ),
        const SizedBox(height: 12),
        PageHeader(
          title: _isEdit ? 'Редагувати практику' : 'Додати практику',
          subtitle: 'Вкажіть основні відомості та період проходження практики.',
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildFormCard()),
            const SizedBox(width: 16),
            const SizedBox(width: 280, child: _PeriodInfoCard()),
          ],
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Основні відомості',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Назва практики *',
              controller: _title,
              enabled: !_loading,
              textInputAction: TextInputAction.next,
              autovalidateMode: _autovalidate,
              validator: Validators.requiredText('Вкажіть назву практики.'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'База / спеціальність *',
              controller: _organization,
              enabled: !_loading,
              textInputAction: TextInputAction.next,
              autovalidateMode: _autovalidate,
              validator: Validators.requiredText(
                'Вкажіть базу або спеціальність.',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateField(
                    label: 'Дата початку *',
                    controller: _start,
                    enabled: !_loading,
                    autovalidateMode: _autovalidate,
                    validator: Validators.requiredDate('Оберіть дату початку.'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DateField(
                    label: 'Дата завершення *',
                    controller: _end,
                    enabled: !_loading,
                    autovalidateMode: _autovalidate,
                    validator: Validators.endDateNotBeforeStart(
                      () => _start.text,
                      emptyMessage: 'Оберіть дату завершення.',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '* Обов’язкові поля. Для збереження потрібен інтернет.',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
    );
  }
}

class _PeriodInfoCard extends StatelessWidget {
  const _PeriodInfoCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_note_outlined, color: AppColors.primaryMuted),
          SizedBox(height: 12),
          Text(
            'Період вашої практики',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text(
            'Дата завершення має бути не раніше дати початку. Записи '
            'щоденника можна додавати лише в межах цього періоду.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
