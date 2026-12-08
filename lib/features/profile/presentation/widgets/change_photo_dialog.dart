import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/photo_validation.dart';

/// An image chosen on the device and checked (format and size).
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });

  final Uint8List bytes;
  final String fileName;
  final String contentType;
}

/// Result of the dialog. If the dialog is cancelled, no result is returned.
class PhotoDialogResult {
  const PhotoDialogResult.upload(PickedPhoto this.file);

  const PhotoDialogResult.remove() : file = null;

  /// The file to upload, or `null` when the photo must be removed.
  final PickedPhoto? file;
}

/// Profile photo dialog (FR7): choose an image on the device or remove the
/// current photo.
class ChangePhotoDialog extends StatefulWidget {
  const ChangePhotoDialog({super.key, required this.currentUrl});

  final String? currentUrl;

  @override
  State<ChangePhotoDialog> createState() => _ChangePhotoDialogState();
}

class _ChangePhotoDialogState extends State<ChangePhotoDialog> {
  PickedPhoto? _picked;
  bool _removed = false;
  bool _picking = false;
  String? _error;

  bool get _hasCurrentPhoto => widget.currentUrl != null;
  bool get _canSave => _picked != null || _removed;

  Future<void> _pick() async {
    setState(() {
      _picking = true;
      _error = null;
    });

    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      // The user closed the file window without choosing anything.
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final problem = validatePhoto(
        fileName: file.name,
        sizeBytes: bytes.length,
        mimeType: file.mimeType,
      );
      if (!mounted) return;
      if (problem != null) {
        setState(() => _error = problem);
        return;
      }

      setState(() {
        _picked = PickedPhoto(
          bytes: bytes,
          fileName: file.name,
          contentType: photoContentType(file.name, mimeType: file.mimeType)!,
        );
        _removed = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Не вдалося відкрити файл. Спробуйте ще раз.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _remove() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити фото?',
      message: 'Після збереження буде показано стандартний аватар.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _removed = true;
      _picked = null;
      _error = null;
    });
  }

  Widget _preview() {
    final picked = _picked;
    if (picked != null) {
      return ClipOval(
        child: Image.memory(
          picked.bytes,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        ),
      );
    }
    return AppAvatar(size: 96, photoUrl: _removed ? null : widget.currentUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
              Center(child: _preview()),
              const SizedBox(height: 20),
              Center(
                child: SecondaryButton(
                  label: _picking ? 'Відкриття…' : 'Обрати з пристрою',
                  icon: Icons.photo_library_outlined,
                  onPressed: _picking ? null : _pick,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Підтримуються зображення JPG, PNG або WebP до 5 МБ.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                FormMessage(text: _error!),
              ],
              const Divider(height: 32, color: AppColors.divider),
              Align(
                alignment: Alignment.centerLeft,
                child: TextLinkButton(
                  label: 'Видалити поточне фото',
                  icon: Icons.delete_outline,
                  destructive: true,
                  onPressed: _hasCurrentPhoto && !_removed && !_picking
                      ? _remove
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Для зміни фото потрібен інтернет.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
                    onPressed: _canSave && !_picking
                        ? () => Navigator.of(context).pop(
                            _picked == null
                                ? const PhotoDialogResult.remove()
                                : PhotoDialogResult.upload(_picked!),
                          )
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
