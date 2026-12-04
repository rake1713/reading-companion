import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/widgets/book_cover.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onTap});

  final ShelfEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: BookCover(url: entry.coverUrl, width: 40),
      title: Text(entry.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${entry.author} · ${entry.status.label}'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: entry.progress),
          const SizedBox(height: 4),
          Text('${entry.pagesRead} / ${entry.totalPages} pages'),
        ],
      ),
      trailing: switch (entry.stars) {
        final s? => Text(s),
        null => null,
      },
      onTap: onTap,
    );
  }
}
