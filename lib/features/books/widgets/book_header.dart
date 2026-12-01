import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/widgets/book_cover.dart';

class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(url: book.coverUrl, width: 96),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: text.titleLarge),
                const SizedBox(height: 8),
                Text(book.author),
                if (book.year case final y?) Text('First published $y'),
                if (book.pages case final p?) Text('About $p pages'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
