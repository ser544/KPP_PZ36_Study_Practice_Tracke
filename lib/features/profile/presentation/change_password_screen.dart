import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

/// Екран «Змінити пароль» (FR6). Перевірок немає: кнопка повертає
/// користувача до профілю.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackLink(
              label: 'Мій профіль',
              onPressed: () => context.go(AppRoutes.profile),
            ),
            const SizedBox(height: 12),
            const PageHeader(
              title: 'Змінити пароль',
              subtitle: 'Підтвердіть поточний пароль і вкажіть новий.',
            ),
            const SizedBox(height: 24),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PasswordField(
                    label: 'Поточний пароль *',
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  const PasswordField(
                    label: 'Новий пароль *',
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  const PasswordField(
                    label: 'Підтвердження нового пароля *',
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '* Обов’язкові поля. Для зміни пароля потрібен інтернет.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      PrimaryButton(
                        label: 'Змінити пароль',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Пароль змінено.')),
                          );
                          context.go(AppRoutes.profile);
                        },
                      ),
                      const SizedBox(width: 12),
                      TextLinkButton(
                        label: 'Скасувати',
                        onPressed: () => context.go(AppRoutes.profile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
