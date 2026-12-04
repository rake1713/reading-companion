import 'package:flutter/material.dart';

class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.initial,
    required this.onSearch,
    this.focusNode,
    this.onClear,
  });

  final String initial;
  final ValueChanged<String> onSearch;
  final FocusNode? focusNode;
  final VoidCallback? onClear;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onClear?.call();
    widget.focusNode?.requestFocus();
  }

  void _submit(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    if (q.length < 3) {
      setState(() => _error = 'Type at least 3 letters');
      return;
    }
    widget.onSearch(q);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        decoration: InputDecoration(
          labelText: 'Search by title or author',
          errorText: _error,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.clear),
            onPressed: _clear,
          ),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: _submit,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }
}
