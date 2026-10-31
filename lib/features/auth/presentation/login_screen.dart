import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/app_analytics.dart';
import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

/// Sign-in screen (FR2): validated form and Firebase Auth sign-in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;

  /// Switches to `always` after the first failed submit, so errors
  /// update live while the user corrects them.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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
      await authRepository.signIn(
        email: _email.text,
        password: _password.text,
      );
      // The router redirect opens the home screen once the user is signed in.
      AppAnalytics.logLogin();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Вхід до акаунта',
      subtitle: 'Продовжіть роботу зі своїми практиками.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              textInputAction: TextInputAction.done,
              enabled: !_loading,
              autovalidateMode: _autovalidate,
              validator: Validators.requiredPassword,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextLinkButton(
                label: 'Забули пароль?',
                onPressed:
                    _loading ? null : () => context.go(AppRoutes.forgotPassword),
              ),
            ),
            if (_error != null) ...[
              FormMessage(text: _error!),
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 8),
            PrimaryButton(
              label: 'Увійти',
              expanded: true,
              loading: _loading,
              onPressed: _submit,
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
                onPressed:
                    _loading ? null : () => context.go(AppRoutes.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
