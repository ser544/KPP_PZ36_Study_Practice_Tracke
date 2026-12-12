import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/data/auth_failure.dart';
import '../../auth/state/auth_provider.dart';
import '../data/storage_failure.dart';
import '../state/profile_provider.dart';
import 'widgets/change_photo_dialog.dart';
import '../../../core/config/app_config.dart';
import '../../../core/dev/sentry_test_button.dart';

/// "My profile" screen (FR4, FR22). The data comes from [ProfileProvider].
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _savingPhoto = false;

  Future<void> _changePhoto(String? currentUrl) async {
    final result = await showDialog<PhotoDialogResult>(
      context: context,
      builder: (context) => ChangePhotoDialog(currentUrl: currentUrl),
    );
    if (result == null || !mounted) return;

    final profile = context.read<ProfileProvider>();
    final file = result.file;
    setState(() => _savingPhoto = true);
    try {
      if (file == null) {
        await profile.removePhoto();
      } else {
        await profile.uploadPhoto(
          bytes: file.bytes,
          fileName: file.fileName,
          contentType: file.contentType,
        );
      }
      if (mounted) {
        showInfoSnackBar(
          context,
          file == null ? 'Фото профілю видалено.' : 'Фото профілю оновлено.',
        );
      }
    } catch (error) {
      if (mounted) {
        showInfoSnackBar(context, switch (error) {
          AuthFailure(:final message) => message,
          StorageFailure(:final message) => message,
          _ => 'Не вдалося оновити фото. Спробуйте ще раз.',
        });
      }
    } finally {
      if (mounted) setState(() => _savingPhoto = false);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message:
          'Збережену сесію та локальні дані на цьому пристрої буде '
          'очищено. Для нового входу потрібен інтернет.',
      confirmLabel: 'Вийти',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    // The router redirects to the sign-in screen after signing out.
    await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final profile = provider.profile;
    if (profile == null) return const SizedBox.shrink();

    final progress = provider.uploadProgress;
    final photoLabel = !_savingPhoto
        ? 'Змінити фото'
        : progress == null
        ? 'Збереження…'
        : 'Завантаження ${(progress * 100).round()}%';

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
                      AppAvatar(size: 72, photoUrl: profile.photoUrl),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName.isEmpty
                                ? 'Без імені'
                                : profile.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextLinkButton(
                            label: photoLabel,
                            icon: Icons.image_outlined,
                            onPressed: _savingPhoto
                                ? null
                                : () => _changePhoto(profile.photoUrl),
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
                      const SizedBox(width: 12),
                    ],
                  ),
                  if (AppConfig.enableTestTools) ...[
                    const SizedBox(height: 12),
                    const SentryTestButton(),
                  ],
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
