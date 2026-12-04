import 'package:flutter/material.dart';
import 'package:reading_tracker/features/books/widgets/book_cover.dart';
import 'package:reading_tracker/features/shelf/entry_with_book.dart';

class EntryProgress extends StatelessWidget {
  const EntryProgress({super.key, required this.view});

  final EntryWithBook view;

  @override
  Widget build(BuildContext context) {
    final e = view.entry;
    final text = Theme.of(context).textTheme;
    final review = e.review;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(url: e.coverUrl, width: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.title, style: text.titleLarge),
                      Text(e.author),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: e.progress),
            const SizedBox(height: 8),
            Text(view.progressText),
            Text('${e.pagesRead} / ${e.totalPages} pages'),
            const SizedBox(height: 8),
            Text(switch (e.stars) {
              final s? => '${e.status.label} · $s',
              null => e.status.label,
            }),
            Text(view.startedText),
            if (review != null) ...[
              const SizedBox(height: 12),
              Text('"$review"', style: text.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
