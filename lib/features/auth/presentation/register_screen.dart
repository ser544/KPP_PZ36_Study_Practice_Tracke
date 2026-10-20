import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/widgets.dart';

/// Екран реєстрації (FR1). Кнопка «Зареєструватися» без перевірок
/// переходить на головний екран.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Створіть акаунт',
      subtitle: 'Заповніть дані, щоб почати облік практики.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Ім’я',
                  textInputAction: TextInputAction.next,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: AppTextField(
                  label: 'Прізвище',
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          const PasswordField(
            label: 'Підтвердження пароля',
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Зареєструватися',
            expanded: true,
            onPressed: () => context.go(AppRoutes.practices),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextLinkButton(
              label: 'Вже є акаунт? Увійти',
              onPressed: () => context.go(AppRoutes.login),
            ),
          ),
        ],
      ),
    );
  }
}
