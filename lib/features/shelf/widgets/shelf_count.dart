import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

class ShelfCount extends StatelessWidget {
  const ShelfCount({super.key});

  @override
  Widget build(BuildContext context) {
    // select: this text rebuilds only when the number of books changes,
    // not on every loading / error change of the model
    final count = context.select<ShelfModel, int>((m) => m.items.length);
    return Text('My shelf ($count)');
  }
}
