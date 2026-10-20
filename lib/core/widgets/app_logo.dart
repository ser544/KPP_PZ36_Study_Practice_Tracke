import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Логотип із назвою застосунку.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.edit_note, color: Colors.white, size: size * 0.6),
        ),
        const SizedBox(width: 12),
        const Text(
          'Трекер навчальної практики',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
