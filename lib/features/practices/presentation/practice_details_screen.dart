import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/practice.dart';
import '../data/models/skill.dart';
import '../state/failure_message.dart';
import '../state/practices_provider.dart';
import '../state/skills_provider.dart';
import 'widgets/practice_overview_tab.dart';
import 'widgets/practice_scope.dart';
import 'widgets/practice_tab_bar.dart';

/// Practice page, "Огляд" tab. The other tabs are separate pages
/// (see [PracticeTabBar]).
class PracticeDetailsScreen extends StatefulWidget {
  const PracticeDetailsScreen({super.key, required this.practiceId});

  final String practiceId;

  @override
  State<PracticeDetailsScreen> createState() => _PracticeDetailsScreenState();
}

class _PracticeDetailsScreenState extends State<PracticeDetailsScreen> {
  /// True while the practice is being deleted (a spinner replaces the page).
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    // Refresh the overview numbers every time the screen is opened.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PracticesProvider>().loadStats(widget.practiceId);
      }
    });
  }

  Future<void> _delete(Practice practice) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити практику?',
      message:
          'Практику «${practice.title}» разом із завданнями, записами '
          'щоденника та навичками буде видалено. Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final practices = context.read<PracticesProvider>();
    final skills = context.read<SkillsProvider>();
    setState(() => _deleting = true);
    try {
      await practices.delete(practice.id);
      // The skills of the practice were deleted together with it.
      await skills.load();
      if (!mounted) return;
      showInfoSnackBar(context, 'Практику видалено.');
      context.go(AppRoutes.practices);
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showInfoSnackBar(
        context,
        failureMessage(error, fallback: 'Не вдалося видалити практику.'),
      );
    }
  }

  Future<void> _deleteSkill(Skill skill) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити навичку?',
      message:
          'Навичку «${skill.title}» буде видалено. '
          'Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final skills = context.read<SkillsProvider>();
    try {
      await skills.delete(skill.id);
      if (mounted) showInfoSnackBar(context, 'Навичку видалено.');
    } catch (error) {
      if (mounted) {
        showInfoSnackBar(
          context,
          failureMessage(error, fallback: 'Не вдалося видалити навичку.'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_deleting) return const LoadingView();

    return PracticeScope(
      practiceId: widget.practiceId,
      builder: (context, practice) => _buildPage(context, practice),
    );
  }

  Widget _buildPage(BuildContext context, Practice practice) {
    final practices = context.watch<PracticesProvider>();
    final skills = context.watch<SkillsProvider>().forPractice(practice.id);
    final stats = practices.statsOf(practice.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: 'Усі практики',
          onPressed: () => context.go(AppRoutes.practices),
        ),
        const SizedBox(height: 12),
        PageHeader(
          title: practice.title,
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () =>
                    context.go(AppRoutes.practiceEditPath(practice.id)),
              ),
              const SizedBox(width: 8),
              TextLinkButton(
                label: 'Видалити',
                icon: Icons.delete_outline,
                destructive: true,
                onPressed: () => _delete(practice),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'БАЗА / СПЕЦІАЛЬНІСТЬ',
                  value: practice.organization,
                ),
              ),
              Expanded(
                child: _InfoItem(
                  label: 'ПЕРІОД ПРАКТИКИ',
                  value: practice.period,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PracticeTabBar(practiceId: practice.id, current: PracticeTab.overview),
        const SizedBox(height: 16),
        if (stats == null)
          const LoadingView()
        else
          PracticeOverviewTab(
            stats: stats,
            skills: skills,
            today: practices.today,
            onOpenTasks: () =>
                context.go(AppRoutes.practiceTasksPath(practice.id)),
            onAddSkill: () =>
                context.go(AppRoutes.skillNewPath(practiceId: practice.id)),
            onEditSkill: (skill) => context.go(
              AppRoutes.skillEditPath(skill.id, practiceId: practice.id),
            ),
            onDeleteSkill: _deleteSkill,
          ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
