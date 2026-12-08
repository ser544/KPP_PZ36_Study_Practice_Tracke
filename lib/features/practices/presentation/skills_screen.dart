import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../state/skills_provider.dart';
import 'widgets/skill_tile.dart';

/// "Мої навички": all skills of the user.
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Мої навички',
          subtitle: 'Особистий досвід, доступний з усіх ваших практик.',
          action: PrimaryButton(
            label: 'Додати навичку',
            icon: Icons.add,
            onPressed: () => context.go(AppRoutes.skillNewPath()),
          ),
        ),
        const SizedBox(height: 24),
        Consumer<SkillsProvider>(
          builder: (context, provider, _) {
            if (provider.status == LoadStatus.loading) {
              return const LoadingView();
            }
            if (provider.status == LoadStatus.error) {
              return ErrorView(
                message: provider.error ?? 'Не вдалося завантажити навички.',
                onRetry: provider.load,
              );
            }

            final skills = provider.skills;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.school_outlined,
                        color: AppColors.primaryMuted,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Загальна кількість навичок',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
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
                if (skills.isEmpty)
                  const AppCard(
                    child: Text(
                      'У вас ще немає навичок. Натисніть «Додати навичку».',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  AppListCard(
                    children: [
                      for (final skill in skills)
                        SkillTile(
                          skill: skill,
                          onTap: () =>
                              context.go(AppRoutes.skillPath(skill.id)),
                          trailing: const Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: AppColors.primaryMuted,
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
