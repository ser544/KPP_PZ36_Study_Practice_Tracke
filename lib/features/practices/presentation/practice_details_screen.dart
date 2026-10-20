import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/mock_practices.dart';
import 'widgets/practice_overview_tab.dart';

/// Деталі практики (FR21): шапка, інформація та вкладки
/// «Огляд / Завдання / Щоденник». Реалізовано вкладку «Огляд».
class PracticeDetailsScreen extends StatefulWidget {
  const PracticeDetailsScreen({super.key, required this.practiceId});

  final String practiceId;

  @override
  State<PracticeDetailsScreen> createState() => _PracticeDetailsScreenState();
}

class _PracticeDetailsScreenState extends State<PracticeDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _notReady() =>
      showInfoSnackBar(context, 'Ця дія буде доступна в наступних версіях.');

  @override
  Widget build(BuildContext context) {
    final practice = MockData.byId(widget.practiceId);

    if (practice == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackLink(
            label: 'Усі практики',
            onPressed: () => context.go(AppRoutes.practices),
          ),
          const SizedBox(height: 12),
          const PageHeader(title: 'Практику не знайдено'),
        ],
      );
    }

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
                onPressed: _notReady,
              ),
              const SizedBox(width: 8),
              TextLinkButton(
                label: 'Видалити',
                icon: Icons.delete_outline,
                destructive: true,
                onPressed: _notReady,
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
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          dividerColor: AppColors.divider,
          tabs: const [
            Tab(text: 'Огляд'),
            Tab(text: 'Завдання'),
            Tab(text: 'Щоденник'),
          ],
        ),
        const SizedBox(height: 16),
        // TabBarView тут не підходить (екран вже у прокрутці), тому вміст
        // вкладки перемикається за індексом контролера.
        ListenableBuilder(
          listenable: _tabs,
          builder: (context, _) {
            return switch (_tabs.index) {
              0 => PracticeOverviewTab(
                  practice: practice,
                  onOpenTasks: () => _tabs.animateTo(1),
                ),
              1 => const _TabPlaceholder(
                  text: 'Список завдань буде реалізовано в наступних лабораторних.',
                ),
              _ => const _TabPlaceholder(
                  text: 'Щоденник буде реалізовано в наступних лабораторних.',
                ),
            };
          },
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
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }
}
