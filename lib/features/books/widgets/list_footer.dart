import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/books_model.dart';

class ListFooter extends StatelessWidget {
  const ListFooter({super.key, required this.model});

  final BooksModel model;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (model.loadingMore) {
      child = const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (model.moreError != null) {
      child = TextButton.icon(
        onPressed: model.loadMore,
        icon: const Icon(Icons.refresh),
        label: const Text("Couldn't load more · Retry"),
      );
    } else if (model.hasMore) {
      child = const SizedBox(height: 24);
    } else {
      child = Text(
        'No more books',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}
