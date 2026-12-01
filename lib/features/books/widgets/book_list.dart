import 'package:flutter/material.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/widgets/book_tile.dart';

class BookList extends StatelessWidget {
  const BookList(this.books, {super.key});

  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    void open(Book b) =>
        Navigator.of(context).pushNamed(Routes.book, arguments: b);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: 88,
            ),
            itemCount: books.length,
            itemBuilder: (_, i) =>
                BookTile(book: books[i], onTap: () => open(books[i])),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: books.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) =>
              BookTile(book: books[i], onTap: () => open(books[i])),
        );
      },
    );
  }
}
