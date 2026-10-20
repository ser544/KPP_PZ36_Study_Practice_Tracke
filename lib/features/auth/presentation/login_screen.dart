import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/widgets.dart';

/// Екран входу (FR2). Бізнес-логіки немає: кнопка «Увійти»
/// одразу відкриває головний екран, як після успішної авторизації.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Вхід до акаунта',
      subtitle: 'Продовжіть роботу зі своїми практиками.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(
            label: 'Електронна пошта',
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            suffixIcon: Icon(Icons.mail_outline, size: 20),
          ),
          const SizedBox(height: 16),
          const PasswordField(
            label: 'Пароль',
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextLinkButton(
              label: 'Забули пароль?',
              onPressed: () => context.go(AppRoutes.forgotPassword),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Увійти',
            expanded: true,
            onPressed: () => context.go(AppRoutes.practices),
          ),
          const SizedBox(height: 12),
          const Text(
            'Для першого входу потрібен інтернет. Збережена сесія дає доступ '
            'до офлайн-перегляду.',
            style: TextStyle(fontSize: 11, color: Color(0xFF666B7C)),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextLinkButton(
              label: 'Створити акаунт',
              onPressed: () => context.go(AppRoutes.register),
            ),
          ),
        ],
      ),
    );
  }
}
