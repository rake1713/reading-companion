import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/core/widgets/error_view.dart';
import 'package:reading_tracker/core/widgets/loading_view.dart';
import 'package:reading_tracker/core/widgets/message_view.dart';
import 'package:reading_tracker/core/widgets/offline_banner.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/widgets/book_list.dart';
import 'package:reading_tracker/features/books/widgets/search_field.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<BooksModel>();

    Widget body;
    if (m.loading) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = ErrorView(error: e, onRetry: m.reload);
    } else if (m.items.isEmpty) {
      body = MessageView(
        icon: Icons.search_off,
        text: 'No books found for "${m.query}".',
        actionLabel: 'Show Tolkien',
        onAction: () => m.search('tolkien'),
      );
    } else {
      body = RefreshIndicator(onRefresh: m.reload, child: BookList(m.items));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Books'),
        actions: [
          IconButton(
            tooltip: 'My shelf',
            onPressed: () => Navigator.of(context).pushNamed(Routes.shelf),
            icon: const Icon(Icons.bookmarks),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).pushNamed(Routes.settings),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(initial: m.query, onSearch: m.search),
          if (m.fromCache && !m.loading) OfflineBanner(onRetry: m.reload),
          Expanded(child: body),
        ],
      ),
    );
  }
}
