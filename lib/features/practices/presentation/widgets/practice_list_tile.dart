import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/mock_practices.dart';

const double _dateColumnWidth = 120;
const double _chevronWidth = 32;

/// Шапка таблиці практик («НАЗВА ТА БАЗА ПРАКТИКИ / ПОЧАТОК / ЗАВЕРШЕННЯ»).
class PracticeTableHeader extends StatelessWidget {
  const PracticeTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: AppColors.textSecondary,
    );

    return Container(
      color: AppColors.surfaceTint,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: const Row(
        children: [
          Expanded(child: Text('НАЗВА ТА БАЗА ПРАКТИКИ', style: style)),
          SizedBox(
            width: _dateColumnWidth,
            child: Text('ПОЧАТОК', style: style),
          ),
          SizedBox(
            width: _dateColumnWidth,
            child: Text('ЗАВЕРШЕННЯ', style: style),
          ),
          SizedBox(width: _chevronWidth),
        ],
      ),
    );
  }
}

/// Рядок практики у списку.
class PracticeListTile extends StatelessWidget {
  const PracticeListTile({
    super.key,
    required this.practice,
    required this.onTap,
  });

  final Practice practice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const dateStyle = TextStyle(fontSize: 13);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            const IconBadge(icon: Icons.work_outline),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    practice.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    practice.organization,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: _dateColumnWidth,
              child: Text(practice.start, style: dateStyle),
            ),
            SizedBox(
              width: _dateColumnWidth,
              child: Text(practice.end, style: dateStyle),
            ),
            const SizedBox(
              width: _chevronWidth,
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.primaryMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
