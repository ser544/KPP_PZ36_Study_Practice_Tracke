import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../data/mock_practices.dart';
import 'widgets/practice_list_tile.dart';
import '../../../core/analytics/app_analytics.dart';

class PracticesListScreen extends StatelessWidget {
  const PracticesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Мої практики',
          subtitle:
              'Оберіть практику, щоб переглянути завдання, щоденник і підсумки.',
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
                onPressed: () => showInfoSnackBar(
                  context,
                  'Створення практики буде доступне в наступних версіях.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppListCard(
          header: const PracticeTableHeader(),
          children: [
            for (final practice in MockData.practices)
              PracticeListTile(
                practice: practice,
                onTap: () {
                  AppAnalytics.logPracticeOpened(practice.id);
                  context.go(AppRoutes.practiceDetailsPath(practice.id));
                },
              ),
          ],
        ),
      ],
    );
  }
}
