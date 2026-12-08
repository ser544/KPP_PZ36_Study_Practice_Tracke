/*import 'package:flutter/material.dart';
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
*/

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
///
/// The highlighted tab always belongs to the page that is really open: if
/// the router does not leave the page (for example the user chose to stay in
/// a form with unsaved changes), the highlight stays where it was.
class PracticeTabBar extends StatefulWidget {
  const PracticeTabBar({
    super.key,
    required this.practiceId,
    required this.current,
  });

  final String practiceId;
  final PracticeTab current;

  @override
  State<PracticeTabBar> createState() => _PracticeTabBarState();
}

class _PracticeTabBarState extends State<PracticeTabBar>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: PracticeTab.values.length,
    vsync: this,
    initialIndex: widget.current.index,
  );

  @override
  void didUpdateWidget(PracticeTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.index != widget.current.index) {
      _controller.index = widget.current.index;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    // The tab bar has already moved to the tapped tab. Put the highlight
    // back: if the other page really opens, it shows its own tab bar.
    _controller.index = widget.current.index;

    // Tapping the current tab also works: from a task page it leads back to
    // the tab's main page.
    context.go(PracticeTab.values[index].path(widget.practiceId));
  }

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: _controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primary,
      dividerColor: AppColors.divider,
      onTap: _onTap,
      tabs: [for (final tab in PracticeTab.values) Tab(text: tab.label)],
    );
  }
}
