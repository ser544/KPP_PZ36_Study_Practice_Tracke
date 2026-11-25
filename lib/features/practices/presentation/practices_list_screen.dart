import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/analytics/app_analytics.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../state/practices_provider.dart';
import 'widgets/practice_list_tile.dart';

class PracticesListScreen extends StatelessWidget {
  const PracticesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Мої практики',
          subtitle: 'Оберіть практику, щоб переглянути завдання, щоденник і підсумки.',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: 'Переглянути усі навички',
                onPressed: () => context.go(AppRoutes.skills),
              ),
              const SizedBox(width: 12),
              PrimaryButton(
                label: 'Додати практику',
                icon: Icons.add,
                onPressed: () => context.go(AppRoutes.practiceNew),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Consumer rebuilds only this part when the provider notifies.
        Consumer<PracticesProvider>(
          builder: (context, provider, _) {
            if (provider.status == LoadStatus.loading) {
              return const LoadingView();
            }
            if (provider.status == LoadStatus.error) {
              return ErrorView(
                message: provider.error ?? 'Не вдалося завантажити практики.',
                onRetry: provider.load,
              );
            }
            if (provider.practices.isEmpty) {
              return const AppCard(
                child: Text(
                  'У вас ще немає практик. Натисніть «Додати практику».',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }

            return AppListCard(
              header: const PracticeTableHeader(),
              children: [
                for (final practice in provider.practices)
                  PracticeListTile(
                    practice: practice,
                    onTap: () {
                      AppAnalytics.logPracticeOpened(practice.id);
                      context.go(AppRoutes.practiceDetailsPath(practice.id));
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
