import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/analytics/app_analytics.dart';
import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../state/auth_provider.dart';

/// Sign-in screen (FR2): validated form; the request state lives in
/// [AuthProvider].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  /// Switches to `always` after the first failed submit, so errors
  /// update live while the user corrects them.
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
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isBusy) return;

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    // The router redirect opens the home screen once the user is signed in.
    final signedIn = await auth.signIn(
      email: _email.text,
      password: _password.text,
    );
    if (signedIn) AppAnalytics.logLogin();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loading = auth.isBusy;
    final error = auth.error;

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
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.email,
              suffixIcon: const Icon(Icons.mail_outline, size: 20),
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Пароль',
              controller: _password,
              textInputAction: TextInputAction.done,
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.requiredPassword,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextLinkButton(
                label: 'Забули пароль?',
                onPressed: loading
                    ? null
                    : () => context.go(AppRoutes.forgotPassword),
              ),
            ),
            if (error != null) ...[
              FormMessage(text: error),
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 8),
            PrimaryButton(
              label: 'Увійти',
              expanded: true,
              loading: loading,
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
                onPressed: loading
                    ? null
                    : () => context.go(AppRoutes.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
