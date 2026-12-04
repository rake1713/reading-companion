import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.width = 48});

  final String? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(Icons.menu_book, size: width * 0.6);
    final src = url;
    return SizedBox(
      width: width,
      height: width * 1.5,
      child: src == null
          ? placeholder
          : Image.network(
              src,
              fit: BoxFit.cover,
              loadingBuilder: (_, image, progress) =>
                  progress == null ? image : placeholder,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
