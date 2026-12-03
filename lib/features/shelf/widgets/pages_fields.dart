import 'package:flutter/material.dart';
import 'package:reading_tracker/features/shelf/entry_validators.dart';

class PagesFields extends StatelessWidget {
  const PagesFields({super.key, required this.read, required this.total});

  final TextEditingController read;
  final TextEditingController total;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: read,
          decoration: const InputDecoration(labelText: 'Pages read'),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          validator: (v) => validatePagesRead(v, total.text),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: total,
          decoration: const InputDecoration(labelText: 'Total pages'),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          validator: validateTotalPages,
        ),
      ],
    );
  }
}
