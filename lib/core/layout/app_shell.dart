import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/widgets.dart';

/// Каркас внутрішніх екранів: верхня панель, бічне меню та область вмісту.
/// Вміст ([child]) уже обгорнуто у прокрутку і відступи – екранам
/// не потрібен власний Scaffold чи ScrollView.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.currentPath, required this.child});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final content = Column(
            children: [
              const _TopBar(),
              Expanded(
                child: Row(
                  children: [
                    _Sidebar(currentPath: currentPath),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.l,
                          AppSpacing.xl,
                          AppSpacing.xl,
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1200),
                            child: SizedBox(
                              width: double.infinity,
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (constraints.maxWidth >= AppSpacing.minAppWidth) return content;

          // Вікно вужче за мінімальну ширину – дозволяємо горизонтальний скрол.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: AppSpacing.minAppWidth,
              height: constraints.maxHeight,
              child: content,
            ),
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.appBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      /*child: const Row(
        children: [
          AppLogo(),
          Spacer(),
          LanguageSwitcher(),
        ],
      ),*/
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.currentPath});

  final String currentPath;

  @override
  Widget build(BuildContext context) {
    // «Навички» – наслідок практик, тому окремого пункту меню немає,
    // а екран /skills підсвічує пункт «Практики».
    final practicesSelected = currentPath.startsWith(AppRoutes.practices) ||
        currentPath.startsWith(AppRoutes.skills);
    final profileSelected = currentPath.startsWith(AppRoutes.profile);

    return Container(
      width: AppSpacing.sidebarWidth,
      color: AppColors.surfaceTint,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        children: [
          _NavItem(
            icon: Icons.work_outline,
            label: 'Практики',
            selected: practicesSelected,
            onTap: () => context.go(AppRoutes.practices),
          ),
          const SizedBox(height: AppSpacing.xs),
          _NavItem(
            icon: Icons.person_outline,
            label: 'Профіль',
            selected: profileSelected,
            onTap: () => context.go(AppRoutes.profile),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
