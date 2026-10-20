import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/widgets.dart';

/// Екран відновлення пароля (FR3). Листа ніхто не надсилає: показуємо
/// повідомлення і одразу відкриваємо екран нового пароля – так ми
/// імітуємо перехід за посиланням із листа.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Забули пароль?',
      subtitle:
          'Введіть електронну пошту. Ми надішлемо посилання для відновлення доступу.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(
            label: 'Електронна пошта',
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            suffixIcon: Icon(Icons.mail_outline, size: 20),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Надіслати посилання',
            expanded: true,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Посилання для відновлення надіслано.'),
                ),
              );
              context.go(AppRoutes.resetPassword);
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
