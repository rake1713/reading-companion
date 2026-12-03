import 'package:flutter/material.dart';

import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/widgets/message_view.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => MessageView(
        icon: Icons.wifi_off,
        text: 'No connection',
        onAction: onRetry,
      ),
      UnauthorizedException() => const MessageView(
        icon: Icons.lock,
        text: 'Please sign in again',
      ),
      NotFoundException() => MessageView(
        icon: Icons.search_off,
        text: 'This is gone. It was deleted or moved.',
        actionLabel: 'Go back',
        onAction: () => Navigator.of(context).maybePop(),
      ),
      ClientException(:final status) => MessageView(
        icon: Icons.block,
        text: 'Request was rejected ($status)',
      ),
      ServerException(:final status) => MessageView(
        icon: Icons.cloud_off,
        text: 'Server error ($status)',
        onAction: onRetry,
      ),
      BadResponseException() => const MessageView(
        icon: Icons.bug_report,
        text: 'Something went wrong.\nPlease report this bug.',
      ),
    };
  }
}
