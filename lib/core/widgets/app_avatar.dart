import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Круглий аватар користувача.
/// Якщо файл assets/images/avatar.jpg відсутній (або [showPhoto] = false),
/// показується стандартний аватар.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.size = 72, this.showPhoto = true});

  final double size;
  final bool showPhoto;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: showPhoto
            ? Image.asset(
                'assets/images/avatar.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(Icons.person, size: size * 0.6, color: AppColors.primaryMuted),
    );
  }
}
