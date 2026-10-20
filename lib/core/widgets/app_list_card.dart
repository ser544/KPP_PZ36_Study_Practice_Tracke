import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Біла картка-список: необов'язковий [header] та рядки [children],
/// розділені тонкими лініями.
class AppListCard extends StatelessWidget {
  const AppListCard({super.key, required this.children, this.header});

  final Widget? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const divider = Divider(height: 1, thickness: 1, color: AppColors.divider);

    final rows = <Widget>[
      if (header != null) ...[header!, divider],
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) divider,
        children[i],
      ],
    ];

    // Material (а не Container) потрібен, щоб InkWell у рядках показував ефект натискання.
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Column(children: rows),
    );
  }
}
