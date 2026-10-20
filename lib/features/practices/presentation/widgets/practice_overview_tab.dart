import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/mock_practices.dart';
import 'skill_tile.dart';

/// Вкладка «Огляд» на екрані деталей практики (FR21):
/// прогрес завдань, статистика та навички.
class PracticeOverviewTab extends StatelessWidget {
  const PracticeOverviewTab({
    super.key,
    required this.practice,
    required this.onOpenTasks,
  });

  final Practice practice;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TaskProgressCard(practice: practice, onOpenTasks: onOpenTasks),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.schedule,
                label: 'Сумарні години',
                value: '${practice.totalHours} год',
                caption: 'За всіма записами цієї практики',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                icon: Icons.school_outlined,
                label: 'Навички практики',
                value: '${practice.skills.length}',
                caption: 'Здобуті під час цієї практики',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                icon: Icons.calendar_today_outlined,
                label: 'До завершення',
                value: practice.daysLeftLabel,
                caption: 'Станом на ${MockData.asOfDate}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SkillsCard(practice: practice),
      ],
    );
  }
}

class _TaskProgressCard extends StatelessWidget {
  const _TaskProgressCard({required this.practice, required this.onOpenTasks});

  final Practice practice;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Виконання завдань',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              TextLinkButton(
                label: 'Перейти до завдань',
                onPressed: onOpenTasks,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${practice.progressPercent}%',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Text(
                '${practice.done} із ${practice.totalTasks} завдань виконано',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: practice.progressPercent / 100,
              minHeight: 6,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _TaskCount(value: practice.todo, label: 'До виконання')),
              const SizedBox(width: 12),
              Expanded(child: _TaskCount(value: practice.inProgress, label: 'В процесі')),
              const SizedBox(width: 12),
              Expanded(child: _TaskCount(value: practice.done, label: 'Виконано')),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskCount extends StatelessWidget {
  const _TaskCount({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$value',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SkillsCard extends StatelessWidget {
  const _SkillsCard({required this.practice});

  final Practice practice;

  @override
  Widget build(BuildContext context) {
    void notReady() =>
        showInfoSnackBar(context, 'Ця дія буде доступна в наступних версіях.');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Навички в цій практиці',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Перегляньте здобуті навички, додайте нову або редагуйте '
                      'існуючу без виходу з деталей практики.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              PrimaryButton(
                label: 'Додати навичку',
                icon: Icons.add,
                onPressed: notReady,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (practice.skills.isEmpty)
            const Text(
              'У цій практиці ще немає навичок.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            )
          else
            AppListCard(
              children: [
                for (final skill in practice.skills)
                  SkillTile(
                    skill: skill,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SecondaryButton(
                          label: 'Редагувати',
                          icon: Icons.edit_outlined,
                          compact: true,
                          onPressed: notReady,
                        ),
                        const SizedBox(width: 8),
                        TextLinkButton(
                          label: 'Видалити',
                          icon: Icons.delete_outline,
                          destructive: true,
                          onPressed: notReady,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
