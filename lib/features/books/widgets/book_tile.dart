import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/widgets/book_cover.dart';

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final year = book.year;
    // select: a tile rebuilds only when its own book joins or leaves the shelf
    final onShelf = context.select<ShelfModel?, bool>(
      (m) => m?.findByBook(book.id) != null,
    );
    return ListTile(
      leading: BookCover(url: book.coverUrl, width: 40),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(year == null ? book.author : '${book.author} · $year'),
      trailing: onShelf
          ? Icon(
              Icons.bookmark_added,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      onTap: onTap,
    );
  }
}
