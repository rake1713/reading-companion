import 'package:flutter/material.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class StatusChips extends StatelessWidget {
  const StatusChips({
    super.key,
    required this.selected,
    required this.countOf,
    required this.onSelected,
  });

  final ReadingStatus? selected;
  final int Function(ReadingStatus? status) countOf;
  final ValueChanged<ReadingStatus?> onSelected;

  Widget _chip(String label, ReadingStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label · ${countOf(status)}'),
        selected: selected == status,
        onSelected: (_) => onSelected(status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _chip('All', null),
          for (final s in ReadingStatus.values) _chip(s.label, s),
        ],
      ),
    );
  }
}
