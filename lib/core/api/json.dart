import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

T read<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('$key: expected $T, got ${value.runtimeType}');
}

BadResponseException badResponse(String detail) {
  if (kDebugMode) log('bad response: $detail', name: 'api');
  return BadResponseException(detail);
}
