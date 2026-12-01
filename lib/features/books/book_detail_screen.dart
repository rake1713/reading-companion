import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/core/widgets/error_view.dart';
import 'package:reading_tracker/core/widgets/loading_view.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/widgets/book_header.dart';
import 'package:reading_tracker/features/books/widgets/book_links.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<BookDetails> _details;

  @override
  void initState() {
    super.initState();
    _details = _load();
  }

  Future<BookDetails> _load() =>
      context.read<BooksModel>().details(widget.book.id);

  Future<void> _addToShelf() async {
    final saved = await Navigator.of(context)
        .pushNamed(Routes.entry, arguments: ShelfEntry.fromBook(widget.book));
    if (saved == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Added to your shelf')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addToShelf,
        icon: const Icon(Icons.bookmark_add),
        label: const Text('Add to my shelf'),
      ),
      body: FutureBuilder<BookDetails>(
        future: _details,
        builder: (context, snapshot) {
          final details = snapshot.data;
          final error = snapshot.error;
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              BookHeader(book: widget.book),
              if (details != null) ...[
                if (details.description case final d?)
                  Padding(padding: const EdgeInsets.all(16), child: Text(d)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final s in details.subjects.take(6))
                        Chip(label: Text(s)),
                    ],
                  ),
                ),
                BookLinks(details: details),
              ] else if (error is ApiException)
                ErrorView(
                  error: error,
                  onRetry: () => setState(() => _details = _load()),
                )
              else
                const SizedBox(height: 120, child: LoadingView()),
            ],
          );
        },
      ),
    );
  }
}
