import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice.dart';
import '../state/diary_provider.dart';
import 'widgets/diary_entry_card.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_section_layout.dart';
import 'widgets/practice_tab_bar.dart';

/// "Щоденник" tab: total hours and all entries, newest first.
class PracticeDiaryScreen extends StatefulWidget {
  const PracticeDiaryScreen({super.key, required this.practiceId});

  final String practiceId;

  @override
  State<PracticeDiaryScreen> createState() => _PracticeDiaryScreenState();
}

class _PracticeDiaryScreenState extends State<PracticeDiaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DiaryProvider>().load(widget.practiceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) {
        return PracticeSectionLayout(
          practice: practice,
          current: PracticeTab.diary,
          backLabel: 'Огляд практики',
          onBack: () => context.go(AppRoutes.practiceDetailsPath(practice.id)),
          title: 'Щоденник',
          subtitle:
              'Записуйте виконану роботу та витрачений час. '
              'Найновіші записи — першими.',
          action: PrimaryButton(
            label: 'Додати запис',
            icon: Icons.add,
            onPressed: () =>
                context.go(AppRoutes.practiceDiaryNewPath(practice.id)),
          ),
          child: _buildBody(practice),
        );
      },
    );
  }

  Widget _buildBody(Practice practice) {
    return Consumer<DiaryProvider>(
      builder: (context, provider, _) {
        final status = provider.statusOf(practice.id);
        if (status == LoadStatus.loading) return const LoadingView();
        if (status == LoadStatus.error) {
          return ErrorView(
            message:
                provider.errorOf(practice.id) ??
                'Не вдалося завантажити щоденник.',
            onRetry: () => provider.load(practice.id),
          );
        }

        final entries = provider.entriesOf(practice.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TotalHoursCard(hours: provider.totalHours(practice.id)),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              const AppCard(
                child: Text(
                  'У цій практиці ще немає записів щоденника.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return DiaryEntryCard(
                    entry: entry,
                    onTap: () => context.go(
                      AppRoutes.practiceDiaryEntryPath(practice.id, entry.id),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _TotalHoursCard extends StatelessWidget {
  const _TotalHoursCard({required this.hours});

  final double hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: AppColors.primaryMuted),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Сумарні години практики',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                formatHours(hours),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'За всіма записами',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
