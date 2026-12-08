import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/models/skill.dart';
import '../state/failure_message.dart';
import '../state/skills_provider.dart';

/// Skill details with edit and delete actions.
class SkillDetailsScreen extends StatefulWidget {
  const SkillDetailsScreen({super.key, required this.skillId});

  final String skillId;

  @override
  State<SkillDetailsScreen> createState() => _SkillDetailsScreenState();
}

class _SkillDetailsScreenState extends State<SkillDetailsScreen> {
  bool _deleting = false;

  void _backToList() => context.go(AppRoutes.skills);

  Future<void> _delete(Skill skill) async {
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
    setState(() => _deleting = true);
    try {
      await skills.delete(skill.id);
      if (!mounted) return;
      showInfoSnackBar(context, 'Навичку видалено.');
      _backToList();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showInfoSnackBar(
        context,
        failureMessage(error, fallback: 'Не вдалося видалити навичку.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_deleting) return const LoadingView();

    final provider = context.watch<SkillsProvider>();
    final skill = provider.byId(widget.skillId);

    if (skill == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackLink(label: 'Мої навички', onPressed: _backToList),
          const SizedBox(height: 12),
          if (provider.status == LoadStatus.loading)
            const LoadingView()
          else if (provider.status == LoadStatus.error)
            ErrorView(
              message: provider.error ?? 'Не вдалося завантажити навички.',
              onRetry: provider.load,
            )
          else
            const PageHeader(title: 'Навичку не знайдено'),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(label: 'Мої навички', onPressed: _backToList),
        const SizedBox(height: 12),
        PageHeader(
          title: 'Деталі навички',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () => context.go(AppRoutes.skillEditPath(skill.id)),
              ),
              const SizedBox(width: 8),
              TextLinkButton(
                label: 'Видалити',
                icon: Icons.delete_outline,
                destructive: true,
                onPressed: () => _delete(skill),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(icon: Icons.school_outlined),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        skill.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 20),
                const Text(
                  'ВАШ ДОСВІД',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  skill.description,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
