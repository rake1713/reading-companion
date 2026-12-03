import 'package:flutter/material.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/widgets/book_tile.dart';

class BookList extends StatefulWidget {
  const BookList(
    this.books, {
    super.key,
    required this.onEndReached,
    this.footer,
  });

  final List<Book> books;
  final VoidCallback onEndReached;
  final Widget? footer;

  @override
  State<BookList> createState() => _BookListState();
}

class _BookListState extends State<BookList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final p = _scroll.position;
    if (p.pixels > p.maxScrollExtent - 400) widget.onEndReached();
  }

  Widget _item(BuildContext context, int i) {
    final footer = widget.footer;
    if (i == widget.books.length && footer != null) return footer;
    final b = widget.books[i];
    return BookTile(
      book: b,
      onTap: () => Navigator.of(context).pushNamed(Routes.book, arguments: b),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.books.length + (widget.footer == null ? 0 : 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: 88,
            ),
            itemCount: count,
            itemBuilder: _item,
          );
        }
        return ListView.separated(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: count,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: _item,
        );
      },
    );
  }
}
