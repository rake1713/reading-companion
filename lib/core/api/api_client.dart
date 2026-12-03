import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/api/json.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    required this.host,
    this._store,
    this.onUnauthorized,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore? _store;
  final String host;
  final VoidCallback? onUnauthorized;

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, path, query);

  Future<Map<String, String>> _headers({bool json = false}) async => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (await _store?.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<dynamic> get(Uri url) async {
    final headers = await _headers();
    return _request(() => _client.get(url, headers: headers));
  }

  Future<dynamic> post(Uri url, Object body) async {
    final headers = await _headers(json: true);
    return _request(
      () => _client.post(url, headers: headers, body: jsonEncode(body)),
      expect: 201,
    );
  }

  Future<dynamic> put(Uri url, Object body) async {
    final headers = await _headers(json: true);
    return _request(
      () => _client.put(url, headers: headers, body: jsonEncode(body)),
      expect: 200,
    );
  }

  Future<void> delete(Uri url) async {
    final headers = await _headers();
    await _request(() => _client.delete(url, headers: headers));
  }

  Future<dynamic> _request(
    Future<http.Response> Function() call, {
    int? expect,
  }) async {
    final watch = Stopwatch()..start();
    final r = await _send(call);
    if (kDebugMode) {
      log(
        '${r.request?.method} ${r.request?.url.path} → ${r.statusCode} '
        '(${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(r);
    if (expect != null && r.statusCode != expect) {
      throw badResponse('expected $expect, got ${r.statusCode}');
    }
    if (r.statusCode == 204) return null;
    return _decode(r);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    if (r.statusCode == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (r.statusCode == 404) throw const NotFoundException();
    if (r.statusCode >= 500) throw ServerException(r.statusCode);
    if (r.statusCode >= 400) throw ClientException(r.statusCode);
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw badResponse(e.message);
    }
  }
}
