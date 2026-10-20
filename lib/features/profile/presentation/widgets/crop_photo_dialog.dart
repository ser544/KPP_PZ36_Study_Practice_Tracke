import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

/// Діалог обрізання фото (FR7). Це візуальний макет: рамка не рухається
/// і зображення не змінюється – лише відтворює дизайн.
class CropPhotoDialog extends StatelessWidget {
  const CropPhotoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Обрізати фото',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              const Text(
                'Розмістіть обличчя в межах області обрізання. '
                'Цей крок можна пропустити.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 240,
                  color: const Color(0xFFDDE3EA),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.person, size: 190, color: Color(0xFFB4BFCA)),
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: CustomPaint(painter: _CropFramePainter()),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextLinkButton(
                  label: 'Використати без обрізання',
                  onPressed: close,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextLinkButton(label: 'Скасувати', onPressed: close),
                  const SizedBox(width: 8),
                  PrimaryButton(label: 'Підтвердити', onPressed: close),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Малює рамку обрізання із сіткою 3×3.
class _CropFramePainter extends CustomPainter {
  const _CropFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final grid = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..strokeWidth = 1;

    canvas.drawRect(Offset.zero & size, frame);
    for (var i = 1; i < 3; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), grid);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), grid);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
