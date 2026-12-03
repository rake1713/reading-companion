import 'package:flutter/material.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class StatusDropdown extends StatelessWidget {
  const StatusDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ReadingStatus value;
  final ValueChanged<ReadingStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<ReadingStatus>(
      isExpanded: true,
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in ReadingStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: (s) {
        if (s != null) onChanged(s);
      },
    );
  }
}
