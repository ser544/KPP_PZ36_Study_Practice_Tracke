import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/app_analytics.dart';
import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

/// Registration screen (FR1): validated form and account creation
/// through Firebase Auth.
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

  bool _loading = false;

  /// Switches to `always` after the first failed submit, so errors
  /// update live while the user corrects them.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;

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
    if (_loading) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await authRepository.signUp(
        firstName: _firstName.text,
        lastName: _lastName.text,
        email: _email.text,
        password: _password.text,
      );
      // The router redirect opens the home screen once the user is signed in.
      AppAnalytics.logSignUp();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    enabled: !_loading,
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
                    enabled: !_loading,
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
              enabled: !_loading,
              autovalidateMode: _autovalidate,
              validator: Validators.email,
              suffixIcon: const Icon(Icons.mail_outline, size: 20),
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Пароль',
              controller: _password,
              textInputAction: TextInputAction.next,
              enabled: !_loading,
              autovalidateMode: _autovalidate,
              validator: Validators.newPassword,
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Підтвердження пароля',
              controller: _confirmPassword,
              textInputAction: TextInputAction.done,
              enabled: !_loading,
              autovalidateMode: _autovalidate,
              validator: Validators.confirmPassword(() => _password.text),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            if (_error != null) ...[
              FormMessage(text: _error!),
              const SizedBox(height: 16),
            ],
            PrimaryButton(
              label: 'Зареєструватися',
              expanded: true,
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextLinkButton(
                label: 'Вже є акаунт? Увійти',
                onPressed: _loading ? null : () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
