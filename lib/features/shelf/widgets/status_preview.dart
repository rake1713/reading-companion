import 'package:flutter/material.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

class StatusPreview extends StatelessWidget {
  const StatusPreview({super.key, required this.read, required this.total});

  final String read;
  final String total;

  @override
  Widget build(BuildContext context) {
    final status = ShelfEntry.statusFor(
      int.tryParse(read.trim()) ?? 0,
      int.tryParse(total.trim()) ?? 0,
    );
    return Row(
      children: [
        const Icon(Icons.flag_outlined, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text('Status: ${status.label} (from the pages)')),
      ],
    );
  }
}
