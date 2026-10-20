import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../data/mock_profile.dart';
import 'widgets/change_photo_dialog.dart';

/// Екран «Мій профіль» (FR4, FR22). Дані користувача – hardcoded.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _hasPhoto = true;

  Future<void> _changePhoto() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ChangePhotoDialog(hasPhoto: _hasPhoto),
    );
    if (result != null && mounted) {
      setState(() => _hasPhoto = result);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Збережену сесію та локальні дані на цьому пристрої буде '
          'очищено. Для нового входу потрібен інтернет.',
      confirmLabel: 'Вийти',
      destructive: true,
    );
    if (confirmed && mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Мій профіль',
              subtitle: 'Ваші особисті дані та доступ до акаунта.',
              action: SecondaryButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () => context.go(AppRoutes.profileEdit),
              ),
            ),
            const SizedBox(height: 24),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppAvatar(size: 72, showPhoto: _hasPhoto),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            MockProfile.fullName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            MockProfile.email,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextLinkButton(
                            label: 'Змінити фото',
                            icon: Icons.image_outlined,
                            onPressed: _changePhoto,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 32, color: AppColors.divider),
                  const Text(
                    'Електронну пошту змінити неможливо.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Доступ до акаунта',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SecondaryButton(
                        label: 'Змінити пароль',
                        icon: Icons.lock_outline,
                        onPressed: () => context.go(AppRoutes.changePassword),
                      ),
                      const SizedBox(width: 12),
                      TextLinkButton(
                        label: 'Вийти',
                        icon: Icons.logout,
                        destructive: true,
                        onPressed: _logout,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Вихід очищає збережену сесію та локальні дані на цьому пристрої.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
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
