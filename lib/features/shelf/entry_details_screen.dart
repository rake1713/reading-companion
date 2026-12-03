import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/shelf/entry_with_book.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/widgets/delete_entry.dart';
import 'package:reading_tracker/features/shelf/widgets/entry_book_info.dart';
import 'package:reading_tracker/features/shelf/widgets/entry_progress.dart';
import 'package:reading_tracker/features/shelf/widgets/quick_pages.dart';

class EntryDetailsScreen extends StatefulWidget {
  const EntryDetailsScreen({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  State<EntryDetailsScreen> createState() => _EntryDetailsScreenState();
}

class _EntryDetailsScreenState extends State<EntryDetailsScreen> {
  late Future<BookDetails> _book;

  @override
  void initState() {
    super.initState();
    _book = _load();
  }

  Future<BookDetails> _load() =>
      context.read<BooksModel>().details(widget.entry.bookKey);

  Future<void> _edit(ShelfEntry e) async {
    final saved = await Navigator.of(context)
        .pushNamed(Routes.entry, arguments: e);
    if (saved == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _delete(ShelfEntry e) async {
    final deleted = await deleteEntry(context, e);
    if (deleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final entry =
        context.select<ShelfModel, ShelfEntry?>(
          (m) => m.byId(widget.entry.id),
        ) ??
        widget.entry;
    return Scaffold(
      appBar: AppBar(
        title: const Text('On my shelf'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => _edit(entry),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(entry),
          ),
        ],
      ),
      body: FutureBuilder<BookDetails>(
        future: _book,
        builder: (context, snapshot) {
          final view = EntryWithBook(entry, snapshot.data);
          final progress = Column(
            children: [
              EntryProgress(view: view),
              QuickPages(entry: entry),
            ],
          );
          final info = EntryBookInfo(
            view: view,
            loading: snapshot.connectionState == ConnectionState.waiting,
            onRetry: () => setState(() => _book = _load()),
          );
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 600) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: SingleChildScrollView(child: progress)),
                    Expanded(child: SingleChildScrollView(child: info)),
                  ],
                );
              }
              return ListView(children: [progress, info]);
            },
          );
        },
      ),
    );
  }
}
