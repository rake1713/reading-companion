import 'package:flutter/material.dart';

class RatingDropdown extends StatelessWidget {
  const RatingDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      isExpanded: true,
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        const DropdownMenuItem(value: 0, child: Text('Not rated')),
        for (var r = 1; r <= 5; r++)
          DropdownMenuItem(value: r, child: Text('★ $r')),
      ],
      onChanged: (r) {
        if (r != null) onChanged(r);
      },
    );
  }
}
