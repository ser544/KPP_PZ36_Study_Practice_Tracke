import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/mock_practices.dart';
import 'widgets/skill_tile.dart';

/// Екран «Мої навички» (FR15): особистий досвід з усіх практик.
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const skills = MockData.skills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Мої навички',
          subtitle: 'Особистий досвід, доступний з усіх ваших практик.',
          action: PrimaryButton(
            label: 'Додати навичку',
            icon: Icons.add,
            onPressed: () => showInfoSnackBar(
              context,
              'Додавання навички буде доступне в наступних версіях.',
            ),
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Row(
            children: [
              const Icon(Icons.school_outlined, color: AppColors.primaryMuted),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Загальна кількість навичок',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                '${skills.length}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppListCard(
          children: [
            for (final skill in skills)
              SkillTile(
                skill: skill,
                trailing: Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.primaryMuted,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
