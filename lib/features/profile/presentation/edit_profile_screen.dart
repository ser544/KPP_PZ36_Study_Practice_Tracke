import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/forms/unsaved_changes.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/data/auth_failure.dart';
import '../state/profile_provider.dart';

/// "Edit profile" screen (FR5): only the first and last name can change,
/// the email is read-only.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;

  bool _loading = false;
  String? _error;

  /// Set right before the form closes after a successful save, so that the
  /// router does not ask about unsaved changes.
  bool _saved = false;
  late final String _initialSnapshot;

  String _snapshot() => [_firstName.text, _lastName.text].join('\u241F');

  bool _hasChanges() => !_saved && _snapshot() != _initialSnapshot;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().profile;

    _firstName = TextEditingController(text: profile?.firstName ?? '');
    _lastName = TextEditingController(text: profile?.lastName ?? '');
    _email = TextEditingController(text: profile?.email ?? '');

    _initialSnapshot = _snapshot();
    UnsavedChanges.register(_hasChanges);
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    UnsavedChanges.unregister(_hasChanges);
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
      await context.read<ProfileProvider>().updateName(
        firstName: _firstName.text,
        lastName: _lastName.text,
      );
      if (!mounted) return;
      _saved = true;
      showInfoSnackBar(context, 'Зміни профілю збережено.');
      context.go(AppRoutes.profile);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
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
              title: 'Редагувати профіль',
              subtitle: 'Можна змінити лише ім’я та прізвище.',
            ),
            const SizedBox(height: 24),
            AppCard(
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
                            textInputAction: TextInputAction.done,
                            enabled: !_loading,
                            autovalidateMode: _autovalidate,
                            validator: Validators.personName(
                              'Введіть прізвище',
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Електронна пошта — лише перегляд',
                      controller: _email,
                      readOnly: true,
                      suffixIcon: const Icon(
                        Icons.lock_outline,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Електронна пошта не редагується.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Для збереження потрібен інтернет.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      FormMessage(text: _error!),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      children: [
                        PrimaryButton(
                          label: 'Зберегти',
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
