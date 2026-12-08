import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/forms/unsaved_changes.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/hours.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/diary_entry.dart';
import '../data/models/practice.dart';
import '../state/diary_provider.dart';
import '../state/practices_provider.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';

/// Create (`entryId == null`) or edit a diary entry.
class DiaryFormScreen extends StatefulWidget {
  const DiaryFormScreen({super.key, required this.practiceId, this.entryId});

  final String practiceId;
  final String? entryId;

  @override
  State<DiaryFormScreen> createState() => _DiaryFormScreenState();
}

class _DiaryFormScreenState extends State<DiaryFormScreen> {
  @override
  void initState() {
    super.initState();
    // When editing, the entry may not be loaded yet (page opened directly).
    if (widget.entryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<DiaryProvider>().load(widget.practiceId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        final entryId = widget.entryId;
        if (entryId == null) return _DiaryForm(practice: practice);

        final diary = context.watch<DiaryProvider>();
        final entry = diary.byId(practice.id, entryId);
        if (entry != null) {
          return _DiaryForm(practice: practice, initial: entry);
        }

        final status = diary.statusOf(practice.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackLink(
              label: 'Щоденник практики',
              onPressed: () =>
                  context.go(AppRoutes.practiceDiaryPath(practice.id)),
            ),
            const SizedBox(height: 12),
            if (status == LoadStatus.loading)
              const LoadingView()
            else if (status == LoadStatus.error)
              ErrorView(
                message:
                    diary.errorOf(practice.id) ??
                    'Не вдалося завантажити щоденник.',
                onRetry: () => diary.load(practice.id),
              )
            else
              const PageHeader(title: 'Запис не знайдено'),
          ],
        );
      },
    );
  }
}

class _DiaryForm extends StatefulWidget {
  const _DiaryForm({required this.practice, this.initial});

  final Practice practice;

  /// The entry being edited, or `null` when creating a new one.
  final DiaryEntry? initial;

  @override
  State<_DiaryForm> createState() => _DiaryFormState();
}

class _DiaryFormState extends State<_DiaryForm> {
  final _formKey = GlobalKey<FormState>();

  late final DateTime _today;
  late final TextEditingController _date;
  late final TextEditingController _hours;
  late final TextEditingController _text;

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// The state of saving lives in the provider.
  bool get _loading => context.watch<DiaryProvider>().isSaving;
  String? get _error => context.watch<DiaryProvider>().saveError;

  /// Set right before the form closes after a successful save, so that the
  /// router does not ask about unsaved changes.
  bool _saved = false;
  late final String _initialSnapshot;

  String _snapshot() => [_date.text, _hours.text, _text.text].join('\u241F');

  bool _hasChanges() => !_saved && _snapshot() != _initialSnapshot;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _today = context.read<PracticesProvider>().today;

    // A new entry gets today's date when it lies inside the practice period.
    final defaultDate = widget.practice.containsDate(_today)
        ? formatDate(_today)
        : '';

    _date = TextEditingController(
      text: initial == null ? defaultDate : formatDate(initial.date),
    );
    _hours = TextEditingController(
      text: initial == null ? '' : hoursToInput(initial.hours),
    );
    _text = TextEditingController(text: initial?.text);
    _initialSnapshot = _snapshot();
    UnsavedChanges.register(_hasChanges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DiaryProvider>().clearSaveError();
    });
  }

  @override
  void dispose() {
    _date.dispose();
    _hours.dispose();
    _text.dispose();
    UnsavedChanges.unregister(_hasChanges);
    super.dispose();
  }

  void _cancel() {
    final initial = widget.initial;
    final practiceId = widget.practice.id;
    context.go(
      initial == null
          ? AppRoutes.practiceDiaryPath(practiceId)
          : AppRoutes.practiceDiaryEntryPath(practiceId, initial.id),
    );
  }

  Future<void> _submit() async {
    final diary = context.read<DiaryProvider>();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    // The validators guarantee that both values can be parsed.
    final initial = widget.initial;
    final practiceId = widget.practice.id;
    final saved = await diary.save(
      existing: initial,
      practiceId: practiceId,
      date: parseDate(_date.text)!,
      hours: parseHours(_hours.text)!,
      text: _text.text,
    );
    if (saved == null || !mounted) return;

    _saved = true;
    showInfoSnackBar(context, 'Запис збережено.');
    context.go(
      initial == null
          ? AppRoutes.practiceDiaryPath(practiceId)
          : AppRoutes.practiceDiaryEntryPath(practiceId, initial.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PracticeSectionLayout(
      practice: widget.practice,
      current: PracticeTab.diary,
      backLabel: 'Щоденник практики',
      onBack: _cancel,
      title: _isEdit ? 'Редагувати запис' : 'Додати запис',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildFormCard()),
          const SizedBox(width: 16),
          SizedBox(
            width: 280,
            child: _InfoCard(practice: widget.practice, today: _today),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    final practice = widget.practice;

    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateField(
                    label: 'Дата *',
                    controller: _date,
                    enabled: !_loading,
                    firstDate: practice.startDate,
                    lastDate: practice.endDate,
                    autovalidateMode: _autovalidate,
                    validator: Validators.dateWithin(
                      practice.startDate,
                      practice.endDate,
                      emptyMessage: 'Оберіть дату запису.',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppTextField(
                    label: 'Кількість годин *',
                    controller: _hours,
                    enabled: !_loading,
                    helperText: 'Число більше 0. Не більше 24 год за добу.',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    autovalidateMode: _autovalidate,
                    validator: Validators.hours,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Виконана робота *',
              hint: 'Опишіть виконану роботу',
              controller: _text,
              enabled: !_loading,
              minLines: 5,
              maxLines: 10,
              keyboardType: TextInputType.multiline,
              autovalidateMode: _autovalidate,
              validator: Validators.requiredText(
                'Опишіть виконану роботу.',
                maxLength: 2000,
              ),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.practice, required this.today});

  final Practice practice;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(
      fontSize: 12,
      height: 1.5,
      color: AppColors.textSecondary,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primaryMuted),
          const SizedBox(height: 12),
          const Text(
            'Дата й облік годин',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text('Період практики:', style: bodyStyle),
          const SizedBox(height: 2),
          Text(practice.period, style: bodyStyle),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          const Text(
            'Сума всіх записів за одну дату не може перевищувати 24 години. '
            'Під час редагування поточний запис не враховується двічі.',
            style: bodyStyle,
          ),
          if (practice.containsDate(today)) ...[
            const SizedBox(height: 12),
            Text(
              'Для нового запису за замовчуванням обрано сьогодні: '
              '${formatDate(today)}.',
              style: bodyStyle,
            ),
          ],
        ],
      ),
    );
  }
}
