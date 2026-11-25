import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/models/practice.dart';
import '../../state/practices_provider.dart';

/// Finds the practice by id and builds the page for it.
///
/// While the practices are loading it shows a spinner, after a failed load
/// an error with a retry button, and for an unknown id "not found".
class PracticeScope extends StatelessWidget {
  const PracticeScope({
    super.key,
    required this.practiceId,
    required this.builder,
  });

  final String practiceId;
  final Widget Function(BuildContext context, Practice practice) builder;

  @override
  Widget build(BuildContext context) {
    final practices = context.watch<PracticesProvider>();
    final practice = practices.byId(practiceId);
    if (practice != null) return builder(context, practice);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(
          label: 'Усі практики',
          onPressed: () => context.go(AppRoutes.practices),
        ),
        const SizedBox(height: 12),
        if (practices.status == LoadStatus.loading)
          const LoadingView()
        else if (practices.status == LoadStatus.error)
          ErrorView(
            message: practices.error ?? 'Не вдалося завантажити практику.',
            onRetry: practices.load,
          )
        else
          const PageHeader(title: 'Практику не знайдено'),
      ],
    );
  }
}
