import 'package:flutter/material.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class StatusFilterRow extends StatelessWidget {
  const StatusFilterRow({super.key, required this.status, this.onClear});

  final ReadingStatus status;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          InputChip(
            avatar: const Icon(Icons.filter_list, size: 18),
            label: Text(status.label),
            onDeleted: onClear,
          ),
        ],
      ),
    );
  }
}
