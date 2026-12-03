import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

Future<bool> deleteEntry(BuildContext context, ShelfEntry e) async {
  final shelf = context.read<ShelfModel>();
  final messenger = ScaffoldMessenger.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove from shelf?'),
      content: Text('"${e.title}" will be deleted.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (yes != true) return false;
  try {
    await shelf.remove(e.id);
  } on ApiException {
    messenger.showSnackBar(const SnackBar(content: Text('Could not delete')));
    return false;
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text('"${e.title}" removed'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => _undo(messenger, shelf, e),
      ),
    ),
  );
  return true;
}

Future<void> _undo(
  ScaffoldMessengerState messenger,
  ShelfModel shelf,
  ShelfEntry e,
) async {
  try {
    await shelf.add(e.copyWith(id: ''));
  } on ApiException {
    messenger.showSnackBar(const SnackBar(content: Text('Could not undo')));
  }
}
