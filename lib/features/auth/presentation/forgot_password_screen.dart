import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/layout/auth_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../state/auth_provider.dart';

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
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isBusy) return;

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    await auth.sendPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loading = auth.isBusy;
    final error = auth.error;

    return AuthLayout(
      title: 'Забули пароль?',
      subtitle: 'Введіть електронну пошту. Ми надішлемо посилання для відновлення доступу.',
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
              enabled: !loading,
              autovalidateMode: _autovalidate,
              validator: Validators.email,
              onSubmitted: (_) => _submit(),
              suffixIcon: const Icon(Icons.mail_outline, size: 20),
            ),
            const SizedBox(height: 24),
            if (error != null) ...[
              FormMessage(text: error),
              const SizedBox(height: 16),
            ],
            if (auth.passwordResetSent) ...[
              const FormMessage(
                isError: false,
                text:
                    'Якщо акаунт із такою поштою існує, ми надіслали на неї '
                    'лист із посиланням для відновлення пароля. '
                    'Перевірте також папку «Спам».',
              ),
              const SizedBox(height: 16),
            ],
            PrimaryButton(
              label: 'Надіслати посилання',
              expanded: true,
              loading: loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextLinkButton(
                label: 'Повернутися до входу',
                onPressed: loading ? null : () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
