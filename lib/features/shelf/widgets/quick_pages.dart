import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

class QuickPages extends StatefulWidget {
  const QuickPages({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  State<QuickPages> createState() => _QuickPagesState();
}

class _QuickPagesState extends State<QuickPages> {
  bool _busy = false;

  Future<void> _run(Future<ShelfEntry> Function(ShelfModel m) change) async {
    final shelf = context.read<ShelfModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change(shelf);
    } on ApiException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final done = e.status == ReadingStatus.done || e.totalPages == 0;
    final enabled = !_busy && !done;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in const [10, 25])
            OutlinedButton(
              onPressed: enabled ? () => _run((m) => m.addPages(e, n)) : null,
              child: Text('+$n pages'),
            ),
          FilledButton.icon(
            onPressed: enabled ? () => _run((m) => m.finish(e)) : null,
            icon: const Icon(Icons.check),
            label: const Text('Finished'),
          ),
          if (_busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }
}
