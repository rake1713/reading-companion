import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/widgets/book_cover.dart';

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final year = book.year;
    return ListTile(
      leading: BookCover(url: book.coverUrl, width: 40),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(year == null ? book.author : '${book.author} · $year'),
      onTap: onTap,
    );
  }
}
