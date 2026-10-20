import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/mock_profile.dart';

/// Екран «Редагувати профіль» (FR5): змінюються лише ім'я та прізвище,
/// пошта доступна тільки для перегляду.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstName = TextEditingController(text: MockProfile.firstName);
  final _lastName = TextEditingController(text: MockProfile.lastName);
  final _email = TextEditingController(text: MockProfile.email);

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Зміни профілю збережено.')),
    );
    context.go(AppRoutes.profile);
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Ім’я',
                          controller: _firstName,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          label: 'Прізвище',
                          controller: _lastName,
                          textInputAction: TextInputAction.done,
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
                  Row(
                    children: [
                      PrimaryButton(label: 'Зберегти', onPressed: _save),
                      const SizedBox(width: 12),
                      TextLinkButton(
                        label: 'Скасувати',
                        onPressed: () => context.go(AppRoutes.profile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
