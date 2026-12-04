import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

class ShelfButton extends StatelessWidget {
  const ShelfButton({super.key, required this.book});

  final Book book;

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(context)
        .pushNamed(Routes.entry, arguments: ShelfEntry.fromBook(book));
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Added to your shelf')));
  }

  @override
  Widget build(BuildContext context) {
    // select: only this button rebuilds when this book appears on the shelf
    final onShelf = context.select<ShelfModel?, ShelfEntry?>(
      (m) => m?.findByBook(book.id),
    );
    final checking = context.select<ShelfModel?, bool>(
      (m) => m != null && m.loading && m.items.isEmpty,
    );
    if (checking) {
      return const FloatingActionButton.extended(
        onPressed: null,
        icon: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text('Checking shelf'),
      );
    }
    if (onShelf == null) {
      return FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.bookmark_add),
        label: const Text('Add to my shelf'),
      );
    }
    return FloatingActionButton.extended(
      onPressed: () =>
          Navigator.of(context)
              .pushNamed(Routes.entryDetails, arguments: onShelf),
      icon: const Icon(Icons.bookmark_added),
      label: const Text('On my shelf'),
    );
  }
}
