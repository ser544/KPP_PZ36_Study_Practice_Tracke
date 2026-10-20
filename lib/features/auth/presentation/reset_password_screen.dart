import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/widgets.dart';

/// Екран нового пароля за посиланням (FR3). Кнопка «Зберегти» повертає
/// користувача на екран входу.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Встановіть новий пароль',
      subtitle: 'Введіть новий пароль і підтвердіть його.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PasswordField(
            label: 'Новий пароль',
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          const PasswordField(
            label: 'Підтвердження пароля',
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Зберегти новий пароль',
            expanded: true,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Пароль змінено. Увійдіть знову.')),
              );
              context.go(AppRoutes.login);
            },
          ),
          const SizedBox(height: 16),
          Center(
            child: TextLinkButton(
              label: 'Повернутися до входу',
              onPressed: () => context.go(AppRoutes.login),
            ),
          ),
        ],
      ),
    );
  }
}
