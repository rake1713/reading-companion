import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.onRetry,
    this.text = 'Saved data',
  });

  final VoidCallback onRetry;
  final String text;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: Text('$text · no connection'),
      leading: const Icon(Icons.cloud_off),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
