import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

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
