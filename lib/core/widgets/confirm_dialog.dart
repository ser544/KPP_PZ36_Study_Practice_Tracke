import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'primary_button.dart';
import 'text_link_button.dart';

/// Діалог підтвердження дії. Повертає true, якщо користувач підтвердив.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Скасувати',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      void close(bool value) => Navigator.of(dialogContext).pop(value);

      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          TextLinkButton(label: cancelLabel, onPressed: () => close(false)),
          destructive
              ? FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  onPressed: () => close(true),
                  child: Text(confirmLabel),
                )
              : PrimaryButton(
                  label: confirmLabel,
                  onPressed: () => close(true),
                ),
        ],
      );
    },
  );
  return result ?? false;
}
