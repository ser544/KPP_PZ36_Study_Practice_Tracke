import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Іконка в закругленому світло-індиго квадраті (для рядків списків).
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: size * 0.5, color: AppColors.primary),
    );
  }
}
