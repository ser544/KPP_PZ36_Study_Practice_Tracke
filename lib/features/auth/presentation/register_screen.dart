import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/analytics/app_analytics.dart';
import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../state/auth_provider.dart';

/// Registration screen (FR1): validated form; the request state lives in
/// [AuthProvider].
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearMessages();
    });
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isBusy) return;

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    final registered = await auth.signUp(
      firstName: _firstName.text,
      lastName: _lastName.text,
      email: _email.text,
      password: _password.text,
    );
    if (registered) AppAnalytics.logSignUp();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loading = auth.isBusy;
    final error = auth.error;

    return AuthLayout(
      title: 'Створіть акаунт',
      subtitle: 'Заповніть дані, щоб почати облік практики.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Ім’я',
                    controller: _firstName,
                    textInputAction: TextInputAction.next,
                    enabled: !loading,
                    autovalidateMode: _autovalidate,
                    validator: Validators.personName('Введіть ім’я'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppTextField(
                    label: 'Прізвище',
                    controller: _lastName,
                    textInputAction: TextInputAction.next,
                    enabled: !loading,
                    autovalidateMode: _autovalidate,
                    validator: Validators.personName('Введіть прізвище'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Електронна пошта',
              hint: 'name@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.email,
              suffixIcon: const Icon(Icons.mail_outline, size: 20),
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Пароль',
              controller: _password,
              textInputAction: TextInputAction.next,
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.newPassword,
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Підтвердження пароля',
              controller: _confirmPassword,
              textInputAction: TextInputAction.done,
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.confirmPassword(() => _password.text),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            if (error != null) ...[
              FormMessage(text: error),
              const SizedBox(height: 16),
            ],
            PrimaryButton(
              label: 'Зареєструватися',
              expanded: true,
              loading: loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextLinkButton(
                label: 'Вже є акаунт? Увійти',
                onPressed: loading ? null : () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
