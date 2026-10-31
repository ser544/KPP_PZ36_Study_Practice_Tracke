import 'package:flutter/material.dart';

/// Основна кнопка (заповнена, у формі «пігулки»).
/// Параметр [loading] показує індикатор і блокує повторні натискання.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Widget button;

    if (loading) {
      button = const FilledButton(
        onPressed: null,
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (icon == null) {
      button = FilledButton(onPressed: onPressed, child: Text(label));
    } else {
      button = FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
    }

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
