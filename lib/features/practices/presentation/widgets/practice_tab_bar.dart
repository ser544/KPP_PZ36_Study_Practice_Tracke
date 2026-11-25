import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';

/// Tabs of a practice. Every tab is a separate page with its own address.
enum PracticeTab {
  overview('Огляд'),
  tasks('Завдання'),
  diary('Щоденник');

  const PracticeTab(this.label);

  final String label;

  String path(String practiceId) {
    return switch (this) {
      PracticeTab.overview => AppRoutes.practiceDetailsPath(practiceId),
      PracticeTab.tasks => AppRoutes.practiceTasksPath(practiceId),
      PracticeTab.diary => AppRoutes.practiceDiaryPath(practiceId),
    };
  }
}

/// Tab bar that highlights [current] and opens the page of the tapped tab.
class PracticeTabBar extends StatelessWidget {
  const PracticeTabBar({
    super.key,
    required this.practiceId,
    required this.current,
  });

  final String practiceId;
  final PracticeTab current;

  @override
  Widget build(BuildContext context) {
    // A new controller is created for every page, starting at [current].
    return DefaultTabController(
      length: PracticeTab.values.length,
      initialIndex: current.index,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        dividerColor: AppColors.divider,
        // Tapping the current tab also works: from a task page it leads
        // back to the tab's main page.
        onTap: (index) =>
            context.go(PracticeTab.values[index].path(practiceId)),
        tabs: [for (final tab in PracticeTab.values) Tab(text: tab.label)],
      ),
    );
  }
}
