String? validatePages(String? v) {
  final n = int.tryParse((v ?? '').trim());
  if (n == null) return 'Enter a number';
  if (n < 0) return 'Cannot be negative';
  return null;
}

String? validateTotalPages(String? v) {
  final n = int.tryParse((v ?? '').trim());
  if (n == null || n < 1) return 'Enter how many pages the book has';
  return null;
}

String? validatePagesRead(String? read, String? total) {
  final error = validatePages(read);
  if (error != null) return error;
  final t = int.tryParse((total ?? '').trim());
  final r = int.parse((read ?? '').trim());
  if (t != null && t > 0 && r > t) return 'The book has only $t pages';
  return null;
}
