import 'package:flutter/material.dart';

import 'form_message.dart';
import 'secondary_button.dart';

/// Shown while a list is loading.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Shown when loading failed: the message and a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormMessage(text: message),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Спробувати ще раз',
          icon: Icons.refresh,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
