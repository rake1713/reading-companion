import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:reading_tracker/features/books/book.dart';

class BooksCache {
  const BooksCache();

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/books.json');
  }

  Future<void> save(List<Book> list) async {
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final b in list) b.toJson()]));
  }

  Future<List<Book>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final data = jsonDecode(await file.readAsString()) as List;
    return [
      for (final item in data) Book.fromJson(item as Map<String, dynamic>),
    ];
  }
}
