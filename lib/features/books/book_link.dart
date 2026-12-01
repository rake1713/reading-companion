import 'package:reading_tracker/core/api/json.dart';

class BookLink {
  const BookLink({required this.title, required this.url});

  final String title;
  final String url;

  factory BookLink.fromJson(Map<String, dynamic> json) => BookLink(
    title: read<String>(json, 'title'),
    url: read<String>(json, 'url'),
  );

  Map<String, dynamic> toJson() => {'title': title, 'url': url};

  BookLink copyWith({String? title, String? url}) =>
      BookLink(title: title ?? this.title, url: url ?? this.url);
}
