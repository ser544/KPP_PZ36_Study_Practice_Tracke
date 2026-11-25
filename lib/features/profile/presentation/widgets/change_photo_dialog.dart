import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/avatar_presets.dart';

/// Result of the dialog. A null [url] means "remove the photo".
/// If the dialog is cancelled, no result is returned at all.
class PhotoDialogResult {
  const PhotoDialogResult(this.url);

  final String? url;
}

/// Profile photo dialog (FR7): choose one of the ready-made images
/// or remove the current photo.
class ChangePhotoDialog extends StatefulWidget {
  const ChangePhotoDialog({super.key, required this.currentUrl});

  final String? currentUrl;

  @override
  State<ChangePhotoDialog> createState() => _ChangePhotoDialogState();
}

class _ChangePhotoDialogState extends State<ChangePhotoDialog> {
  late String? _selected = widget.currentUrl;

  bool get _changed => _selected != widget.currentUrl;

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
              Center(child: AppAvatar(size: 96, photoUrl: _selected)),
              const SizedBox(height: 20),
              const Text(
                'Оберіть зображення зі списку',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final url in avatarPresets)
                    _PresetTile(
                      url: url,
                      selected: url == _selected,
                      onTap: () => setState(() => _selected = url),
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
                  onPressed: _selected == null
                      ? null
                      : () => setState(() => _selected = null),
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
                    onPressed: _changed
                        ? () =>
                              Navigator.of(context)
                                  .pop(PhotoDialogResult(_selected))
                        : null,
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

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.url,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: AppAvatar(size: 56, photoUrl: url),
      ),
    );
  }
}
