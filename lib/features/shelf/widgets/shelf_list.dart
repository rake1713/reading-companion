import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/widgets/entry_tile.dart';

class ShelfList extends StatelessWidget {
  const ShelfList(this.entries, {super.key});

  final List<ShelfEntry> entries;

  Future<bool> _confirmDelete(BuildContext context, ShelfEntry e) async {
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
    if (yes != true || !context.mounted) return false;
    try {
      await context.read<ShelfModel>().remove(e.id);
      return true;
    } on ApiException {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not delete')));
      return false;
    }
  }

  Future<void> _edit(BuildContext context, ShelfEntry e) async {
    final saved = await Navigator.of(context)
        .pushNamed(Routes.entry, arguments: e);
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final e = entries[i];
        return Dismissible(
          key: ValueKey(e.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) => _confirmDelete(context, e),
          child: EntryTile(entry: e, onTap: () => _edit(context, e)),
        );
      },
    );
  }
}
