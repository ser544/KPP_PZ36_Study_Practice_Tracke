import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Round user avatar. Shows the image from [photoUrl]; if there is no link,
/// or the image cannot be loaded, the default avatar is shown instead.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.size = 72, this.photoUrl});

  final double size;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    final hasPhoto = url != null && url.isNotEmpty;

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: hasPhoto
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallback(),
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        Icons.person,
        size: size * 0.6,
        color: AppColors.primaryMuted,
      ),
    );
  }
}
