import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/models/practice.dart';
import 'practice_tab_bar.dart';

/// Common frame of the pages inside one practice tab (tasks, diary):
/// back link, title with an optional action, the practice name and period,
/// the tab bar and then the page content.
class PracticeSectionLayout extends StatelessWidget {
  const PracticeSectionLayout({
    super.key,
    required this.practice,
    required this.current,
    required this.backLabel,
    required this.onBack,
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
  });

  final Practice practice;
  final PracticeTab current;
  final String backLabel;
  final VoidCallback onBack;
  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(label: backLabel, onPressed: onBack),
        const SizedBox(height: 12),
        PageHeader(title: title, subtitle: subtitle, action: action),
        const SizedBox(height: 12),
        Text(
          '${practice.title} · ${practice.period}',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        PracticeTabBar(practiceId: practice.id, current: current),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}
