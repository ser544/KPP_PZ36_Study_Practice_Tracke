import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

/// Password recovery screen (FR3). Firebase sends the email with a link,
/// and the user sets the new password on the page behind that link.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  bool _loading = false;

  /// Switches to `always` after the first failed submit, so errors
  /// update live while the user corrects them.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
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
      _sent = false;
    });

    try {
      await authRepository.sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Забули пароль?',
      subtitle:
          'Введіть електронну пошту. Ми надішлемо посилання для відновлення доступу.',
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
              textInputAction: TextInputAction.done,
              enabled: !_loading,
              autovalidateMode: _autovalidate,
              validator: Validators.email,
              onSubmitted: (_) => _submit(),
              suffixIcon: const Icon(Icons.mail_outline, size: 20),
            ),
            const SizedBox(height: 24),
            if (_error != null) ...[
              FormMessage(text: _error!),
              const SizedBox(height: 16),
            ],
            if (_sent) ...[
              const FormMessage(
                isError: false,
                text: 'Якщо акаунт із такою поштою існує, ми надіслали на неї '
                    'лист із посиланням для відновлення пароля. '
                    'Перевірте також папку «Спам».',
              ),
              const SizedBox(height: 16),
            ],
            PrimaryButton(
              label: 'Надіслати посилання',
              expanded: true,
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextLinkButton(
                label: 'Повернутися до входу',
                onPressed: _loading ? null : () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
