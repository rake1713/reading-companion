import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/widgets/book_links.dart';
import 'package:reading_tracker/features/shelf/entry_with_book.dart';

class EntryBookInfo extends StatelessWidget {
  const EntryBookInfo({
    super.key,
    required this.view,
    required this.loading,
    required this.onRetry,
  });

  final EntryWithBook view;
  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final book = view.book;
    if (loading) return const LinearProgressIndicator();
    if (book == null) {
      return ListTile(
        leading: const Icon(Icons.cloud_off),
        title: const Text('Book details need the internet'),
        trailing: TextButton(onPressed: onRetry, child: const Text('Retry')),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (view.description case final d?)
          Padding(padding: const EdgeInsets.all(16), child: Text(d)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [for (final s in view.subjects) Chip(label: Text(s))],
          ),
        ),
        BookLinks(details: book),
      ],
    );
  }
}
