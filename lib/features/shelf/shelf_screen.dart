import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/widgets/error_view.dart';
import 'package:reading_tracker/core/widgets/loading_view.dart';
import 'package:reading_tracker/core/widgets/message_view.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/widgets/shelf_count.dart';
import 'package:reading_tracker/features/shelf/widgets/shelf_list.dart';
import 'package:reading_tracker/features/shelf/widgets/status_filter_row.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShelfModel>();
    final settings = context.watch<SettingsModel?>();
    final status = settings?.status;
    final shown = m.itemsWith(status);

    Widget body;
    if (m.loading && m.items.isEmpty) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = ErrorView(error: e, onRetry: m.load);
    } else if (shown.isEmpty) {
      body = MessageView(
        icon: Icons.bookmark_border,
        text: status == null
            ? 'Your shelf is empty.\nFind a book and add it here.'
            : 'No books with status "${status.label}".',
        actionLabel: 'Find a book',
        onAction: () => Navigator.of(context).pop(),
      );
    } else {
      body = RefreshIndicator(onRefresh: m.refresh, child: ShelfList(shown));
    }

    return Scaffold(
      appBar: AppBar(title: const ShelfCount()),
      body: Column(
        children: [
          if (m.loading && m.items.isNotEmpty && !m.refreshing)
            const LinearProgressIndicator(),
          if (status != null)
            StatusFilterRow(
              status: status,
              onClear: () => settings?.setStatus(null),
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
