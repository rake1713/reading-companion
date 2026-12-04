import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/core/widgets/error_view.dart';
import 'package:reading_tracker/core/widgets/loading_view.dart';
import 'package:reading_tracker/core/widgets/message_view.dart';
import 'package:reading_tracker/core/widgets/offline_banner.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/widgets/book_list.dart';
import 'package:reading_tracker/features/books/widgets/list_footer.dart';
import 'package:reading_tracker/features/books/widgets/recent_searches.dart';
import 'package:reading_tracker/features/books/widgets/search_field.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  Widget _body(BooksModel m) {
    if (m.isStart) {
      return ListView(
        children: [
          if (m.recent.isNotEmpty)
            RecentSearches(
              recent: m.recent,
              onTap: m.search,
              onRemove: m.removeRecent,
              onClear: m.clearRecent,
            ),
          const SizedBox(height: 48),
          MessageView(
            icon: Icons.search,
            text: 'Type a title or an author to find a book.',
            actionLabel: 'Start search',
            onAction: _searchFocus.requestFocus,
          ),
        ],
      );
    }
    if (m.loading && m.items.isEmpty) return const LoadingView();
    if (m.error case final e?) return ErrorView(error: e, onRetry: m.reload);
    if (m.items.isEmpty) {
      return MessageView(
        icon: Icons.search_off,
        text: 'No books found for "${m.query}".',
        actionLabel: 'Search again',
        onAction: _searchFocus.requestFocus,
      );
    }
    return RefreshIndicator(
      onRefresh: m.reload,
      child: BookList(
        m.items,
        onEndReached: m.loadMore,
        footer: m.fromCache || m.restored ? null : ListFooter(model: m),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<BooksModel>();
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
          SearchField(
            key: ValueKey(m.query),
            initial: m.query,
            onClear: m.clear,
            onSearch: m.search,
            focusNode: _searchFocus,
          ),
          if (m.loading && m.items.isNotEmpty) const LinearProgressIndicator(),
          if (m.restored)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.history, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Saved results · pull down to refresh',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (m.fromCache && !m.loading)
            OfflineBanner(
              onRetry: m.reload,
              text: 'Saved results for "${m.itemsQuery}"',
            ),
          Expanded(child: _body(m)),
        ],
      ),
    );
  }
}
