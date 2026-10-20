import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import 'crop_photo_dialog.dart';

/// Діалог зміни фото профілю (FR7).
/// Повертає через Navigator.pop: true – фото є, false – фото видалено,
/// null – діалог скасовано.
class ChangePhotoDialog extends StatefulWidget {
  const ChangePhotoDialog({super.key, required this.hasPhoto});

  final bool hasPhoto;

  @override
  State<ChangePhotoDialog> createState() => _ChangePhotoDialogState();
}

class _ChangePhotoDialogState extends State<ChangePhotoDialog> {
  late bool _hasPhoto = widget.hasPhoto;

  void _openCrop() {
    showDialog<void>(
      context: context,
      builder: (context) => const CropPhotoDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Змінити фото профілю',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Center(child: AppAvatar(size: 96, showPhoto: _hasPhoto)),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _hasPhoto ? 'avatar.jpg · вибране зображення' : 'Фото не вибрано',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SecondaryButton(
                    label: 'Вибрати зображення',
                    icon: Icons.image_outlined,
                    onPressed: () => setState(() => _hasPhoto = true),
                  ),
                  const SizedBox(width: 12),
                  TextLinkButton(
                    label: 'Обрізати',
                    onPressed: _hasPhoto ? _openCrop : null,
                  ),
                ],
              ),
              const Divider(height: 32, color: AppColors.divider),
              Align(
                alignment: Alignment.centerLeft,
                child: TextLinkButton(
                  label: 'Видалити поточне фото',
                  icon: Icons.delete_outline,
                  destructive: true,
                  onPressed:
                      _hasPhoto ? () => setState(() => _hasPhoto = false) : null,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Після видалення фото буде показано стандартний аватар. '
                'Для зміни фото потрібен інтернет.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextLinkButton(
                    label: 'Скасувати',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: 'Зберегти фото',
                    onPressed: () => Navigator.of(context).pop(_hasPhoto),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
