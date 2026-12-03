import 'package:flutter/material.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/widgets/delete_entry.dart';
import 'package:reading_tracker/features/shelf/widgets/entry_tile.dart';

class ShelfList extends StatelessWidget {
  const ShelfList(this.entries, {super.key});

  final List<ShelfEntry> entries;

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
          confirmDismiss: (_) => deleteEntry(context, e),
          child: EntryTile(
            entry: e,
            onTap: () =>
                Navigator.of(context)
                    .pushNamed(Routes.entryDetails, arguments: e),
          ),
        );
      },
    );
  }
}
