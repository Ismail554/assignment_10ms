import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this.prefs,
    required this.shouldFailLoad,
    required this.shouldFailSave,
    required this.shouldForceEmpty,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
    this.checkRealConnectivity = true,
    this.loadAssetJson,
  });

  final SharedPreferences prefs;
  final bool Function() shouldFailLoad;
  final bool Function() shouldFailSave;
  final bool Function() shouldForceEmpty;
  final Duration loadDelay;
  final Duration saveDelay;
  final bool checkRealConnectivity;
  final Future<String> Function()? loadAssetJson;
  List<Map<String, dynamic>>? _cache;

  Future<void> resetReadState() async {
    _cache = null;
    await prefs.remove('notices_read_ids');
    await prefs.remove('notices_read_seeded');
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? req, Future<void>? cancel) async {
    final method = options.method.toUpperCase();
    if (method == 'GET' && options.path == '/notices') return _getNotices(options);
    if (method == 'POST' && options.path == '/notices/read-all') return _markAllRead();
    final match = RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(options.path);
    if (method == 'POST' && match != null) return _setOneRead(match.group(1)!, isRead: match.group(2) == 'read');
    return _json(404, {'error': 'Not found'});
  }

  Future<ResponseBody> _getNotices(RequestOptions options) async {
    if (loadDelay > Duration.zero) await Future<void>.delayed(loadDelay);
    if (shouldFailLoad()) return _json(503, {'error': 'Simulated load failure'});
    if (checkRealConnectivity && !await _hasInternet()) {
      throw DioException.connectionError(requestOptions: options, reason: 'No internet connection');
    }
    if (shouldForceEmpty()) {
      return _json(200, {'server_time': DateTime.now().toIso8601String(), 'notices': <Map<String, dynamic>>[]});
    }
    final notices = await _ensureLoaded();
    final unreadOnly = options.queryParameters['filter'] == 'unread';
    final items = unreadOnly ? notices.where((e) => e['is_read'] == false) : notices;
    return _json(200, {'server_time': DateTime.now().toIso8601String(), 'notices': items.map(Map.of).toList()});
  }

  Future<ResponseBody> _setOneRead(String id, {required bool isRead}) async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    if (shouldFailSave()) return _json(500, {'error': 'Simulated save failure'});
    final notices = await _ensureLoaded();
    final index = notices.indexWhere((e) => e['id'] == id);
    if (index == -1) return _json(404, {'error': 'Notice not found'});
    notices[index]['is_read'] = isRead;
    if (isRead) {
      await _saveReadIds([id]);
    } else {
      await _removeReadId(id);
    }
    return _json(200, {'id': id, 'is_read': isRead});
  }

  Future<ResponseBody> _markAllRead() async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    if (shouldFailSave()) return _json(500, {'error': 'Simulated save failure'});
    final notices = await _ensureLoaded();
    var updated = 0;
    for (final item in notices) {
      if (item['is_read'] == false) {
        item['is_read'] = true;
        updated++;
      }
    }
    await _saveReadIds(notices.map((e) => e['id'] as String));
    return _json(200, {'updated': updated});
  }

  Future<List<Map<String, dynamic>>> _ensureLoaded() async {
    if (_cache != null) return _cache!;
    final raw = await (loadAssetJson?.call() ?? rootBundle.loadString('assets/mock/notices.json'));
    final list = ((jsonDecode(raw) as Map<String, dynamic>)['notices'] as List).cast<Map<String, dynamic>>();
    if (!(prefs.getBool('notices_read_seeded') ?? false)) {
      await _saveReadIds(list.where((e) => e['is_read'] == true).map((e) => e['id'] as String));
    }
    final readIds = (prefs.getStringList('notices_read_ids') ?? const []).toSet();
    return _cache = list.map((e) => {...e, 'is_read': readIds.contains(e['id'] as String)}).toList();
  }

  Future<void> _saveReadIds(Iterable<String> ids) async {
    final merged = (prefs.getStringList('notices_read_ids') ?? const []).toSet()..addAll(ids);
    await prefs.setStringList('notices_read_ids', merged.toList());
    await prefs.setBool('notices_read_seeded', true);
  }

  Future<void> _removeReadId(String id) async {
    final remaining = (prefs.getStringList('notices_read_ids') ?? const []).toSet()..remove(id);
    await prefs.setStringList('notices_read_ids', remaining.toList());
    await prefs.setBool('notices_read_seeded', true);
  }

  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('dns.google').timeout(const Duration(milliseconds: 1500));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }

  ResponseBody _json(int status, Map<String, dynamic> body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
