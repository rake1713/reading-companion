import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:reading_tracker/features/books/book_details.dart';

class BookLinks extends StatelessWidget {
  const BookLinks({super.key, required this.details});

  final BookDetails details;

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url));
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('No app can open this link')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.public),
          title: const Text('Open on openlibrary.org'),
          onTap: () => _open(context, details.pageUrl),
        ),
        for (final link in details.links)
          ListTile(
            leading: const Icon(Icons.link),
            title: Text(link.title),
            subtitle: Text(
              link.url,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => _open(context, link.url),
          ),
      ],
    );
  }
}
