import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/diary_entry.dart';
import '../state/diary_provider.dart';
import '../state/failure_message.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';

/// Full text of one diary entry with edit and delete actions.
class DiaryEntryScreen extends StatefulWidget {
  const DiaryEntryScreen({
    super.key,
    required this.practiceId,
    required this.entryId,
  });

  final String practiceId;
  final String entryId;

  @override
  State<DiaryEntryScreen> createState() => _DiaryEntryScreenState();
}

class _DiaryEntryScreenState extends State<DiaryEntryScreen> {
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DiaryProvider>().load(widget.practiceId);
    });
  }

  void _backToList() =>
      context.go(AppRoutes.practiceDiaryPath(widget.practiceId));

  Future<void> _delete(DiaryEntry entry) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити запис?',
      message:
          'Запис за ${formatDate(entry.date)} буде видалено. '
          'Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final diary = context.read<DiaryProvider>();
    setState(() => _deleting = true);
    try {
      await diary.delete(entry);
      if (!mounted) return;
      showInfoSnackBar(context, 'Запис видалено.');
      _backToList();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showInfoSnackBar(
        context,
        failureMessage(error, fallback: 'Не вдалося видалити запис.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_deleting) return const LoadingView();

    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        final diary = context.watch<DiaryProvider>();
        final entry = diary.byId(practice.id, widget.entryId);

        if (entry == null) {
          final status = diary.statusOf(practice.id);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackLink(label: 'Щоденник практики', onPressed: _backToList),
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
        }

        return PracticeSectionLayout(
          practice: practice,
          current: PracticeTab.diary,
          backLabel: 'Щоденник практики',
          onBack: _backToList,
          title: 'Запис за ${formatDate(entry.date)}',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () => context.go(
                  AppRoutes.practiceDiaryEntryEditPath(practice.id, entry.id),
                ),
              ),
              const SizedBox(width: 8),
              TextLinkButton(
                label: 'Видалити',
                icon: Icons.delete_outline,
                destructive: true,
                onPressed: () => _delete(entry),
              ),
            ],
          ),
          child: _buildCard(entry),
        );
      },
    );
  }

  Widget _buildCard(DiaryEntry entry) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatDateLong(entry.date),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatHours(entry.hours),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
              const SizedBox(height: 16),
              Text(
                entry.text,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
