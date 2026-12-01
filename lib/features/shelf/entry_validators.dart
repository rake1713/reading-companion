String? validatePages(String? v) {
  final n = int.tryParse((v ?? '').trim());
  if (n == null) return 'Enter a number';
  if (n < 0) return 'Cannot be negative';
  return null;
}

String? validatePagesRead(String? read, String? total) {
  final error = validatePages(read);
  if (error != null) return error;
  final t = int.tryParse((total ?? '').trim());
  final r = int.parse((read ?? '').trim());
  if (t != null && r > t) return 'More than $t pages';
  return null;
}
