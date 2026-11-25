import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/data/auth_failure.dart';
import '../../auth/state/auth_provider.dart';
import '../state/profile_provider.dart';

/// "Change password" screen (FR6). The current password is used to
/// re-authenticate the user before the new password is saved.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  String? _error;
  bool _needsRelogin = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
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
      _needsRelogin = false;
    });

    try {
      await context.read<ProfileProvider>().changePassword(
            currentPassword: _current.text,
            newPassword: _new.text,
          );
      if (!mounted) return;
      showInfoSnackBar(context, 'Пароль змінено.');
      context.go(AppRoutes.profile);
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _needsRelogin = e.requiresRecentLogin;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackLink(
              label: 'Мій профіль',
              onPressed: () => context.go(AppRoutes.profile),
            ),
            const SizedBox(height: 12),
            const PageHeader(
              title: 'Змінити пароль',
              subtitle: 'Підтвердіть поточний пароль і вкажіть новий.',
            ),
            const SizedBox(height: 24),
            AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PasswordField(
                      label: 'Поточний пароль *',
                      controller: _current,
                      textInputAction: TextInputAction.next,
                      enabled: !_loading,
                      autovalidateMode: _autovalidate,
                      validator: Validators.requiredPassword,
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      label: 'Новий пароль *',
                      controller: _new,
                      textInputAction: TextInputAction.next,
                      enabled: !_loading,
                      autovalidateMode: _autovalidate,
                      validator: Validators.newPasswordDifferentFrom(
                        () => _current.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      label: 'Підтвердження нового пароля *',
                      controller: _confirm,
                      textInputAction: TextInputAction.done,
                      enabled: !_loading,
                      autovalidateMode: _autovalidate,
                      validator:
                          Validators.confirmPassword(() => _new.text),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '* Обов’язкові поля. Для зміни пароля потрібен інтернет.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      FormMessage(text: _error!),
                      if (_needsRelogin)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextLinkButton(
                            label: 'Вийти й увійти знову',
                            onPressed: () =>
                                context.read<AuthProvider>().signOut(),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      children: [
                        PrimaryButton(
                          label: 'Змінити пароль',
                          loading: _loading,
                          onPressed: _submit,
                        ),
                        const SizedBox(width: 12),
                        TextLinkButton(
                          label: 'Скасувати',
                          onPressed: _loading
                              ? null
                              : () => context.go(AppRoutes.profile),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
