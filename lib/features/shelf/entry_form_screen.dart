import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/widgets/busy_button.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/widgets/date_field.dart';
import 'package:reading_tracker/features/shelf/widgets/pages_fields.dart';
import 'package:reading_tracker/features/shelf/widgets/rating_dropdown.dart';
import 'package:reading_tracker/features/shelf/widgets/status_dropdown.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _pagesRead = TextEditingController(
    text: '${widget.entry.pagesRead}',
  );
  late final _totalPages = TextEditingController(
    text: '${widget.entry.totalPages}',
  );
  late final _review = TextEditingController(text: widget.entry.review);

  late ReadingStatus _status = widget.entry.status;
  late int _rating = widget.entry.rating;
  late DateTime _startedAt = widget.entry.startedAt;

  bool _dirty = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_pagesRead, _totalPages, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() => _dirty = true);

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final review = _review.text.trim();
    final entry = widget.entry.copyWith(
      status: _status,
      pagesRead: int.parse(_pagesRead.text.trim()),
      totalPages: int.parse(_totalPages.text.trim()),
      startedAt: _startedAt,
      rating: _rating,
      review: review.isEmpty ? null : review,
    );
    setState(() => _saving = true);
    final shelf = context.read<ShelfModel>();
    try {
      final saved = entry.isNew
          ? await shelf.add(entry)
          : await shelf.save(entry);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    }
  }

  Future<void> _askToLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.isNew ? 'Add to shelf' : 'Edit'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: _changed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.entry.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(widget.entry.author),
                const SizedBox(height: 16),
                StatusDropdown(value: _status, onChanged: (s) => _status = s),
                const SizedBox(height: 12),
                PagesFields(read: _pagesRead, total: _totalPages),
                const SizedBox(height: 12),
                DateField(
                  value: _startedAt,
                  onChanged: (d) => setState(() {
                    _startedAt = d;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 12),
                RatingDropdown(value: _rating, onChanged: (r) => _rating = r),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _review,
                  decoration: const InputDecoration(labelText: 'Review'),
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                ),
                const SizedBox(height: 24),
                BusyButton(busy: _saving, label: 'Save', onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
