import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Кнопка-посилання без фону: «Забули пароль?», «Скасувати»,
/// а також червона «Видалити» / «Вийти» (destructive).
class TextLinkButton extends StatelessWidget {
  const TextLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final style = destructive
        ? TextButton.styleFrom(foregroundColor: AppColors.error)
        : null;

    return icon == null
        ? TextButton(onPressed: onPressed, style: style, child: Text(label))
        : TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );
  }
}
