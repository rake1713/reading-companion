T read<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('$key: expected $T, got ${value.runtimeType}');
}
