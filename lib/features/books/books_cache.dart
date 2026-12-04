import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:reading_tracker/features/books/book.dart';

typedef SavedSearch = ({String query, List<Book> items});

class BooksCache {
  const BooksCache();

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/books.json');
  }

  Future<void> save(String query, List<Book> list) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'query': query,
        'items': [for (final b in list) b.toJson()],
      }),
    );
  }

  Future<void> delete() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }

  Future<SavedSearch?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      return parse(await file.readAsString());
    } on FileSystemException {
      return null;
    }
  }

  static SavedSearch? parse(String text) {
    try {
      final data = jsonDecode(text);
      if (data is! Map<String, dynamic>) return null;
      final query = data['query'];
      final items = data['items'];
      if (query is! String || items is! List) return null;
      return (
        query: query,
        items: [
          for (final item in items)
            if (item is Map<String, dynamic>) Book.fromJson(item),
        ],
      );
    } on FormatException {
      return null;
    }
  }
}
