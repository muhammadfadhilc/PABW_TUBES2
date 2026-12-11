import 'dart:convert';

import 'package:http/http.dart' as http;

import 'pengaduan.dart';

class PengaduanApi {
  static const _base = String.fromEnvironment('API_BASE_URL');
  static const _timeout = Duration(seconds: 15);
  static const _headers = {'Accept': 'application/json'};
  static const _jsonHeaders = {..._headers, 'Content-Type': 'application/json'};

  Uri _url([int? id]) {
    final base = _base.trim().replaceFirst(RegExp(r'/+$'), '');
    if (base.isEmpty) {
      throw const ApiException('Isi API_BASE_URL saat menjalankan Flutter.');
    }
    return Uri.parse(id == null ? '$base/pengaduan' : '$base/pengaduan/$id');
  }

  Future<List<Pengaduan>> list() async {
    final res = await http.get(_url(), headers: _headers).timeout(_timeout);
    _expect(res, 200);
    final rows = _decode(res)['data'] as List;
    return rows
        .map((row) => Pengaduan.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Pengaduan> detail(int id) async {
    final res = await http.get(_url(id), headers: _headers).timeout(_timeout);
    _expect(res, 200);
    return Pengaduan.fromJson(_decode(res)['data'] as Map<String, dynamic>);
  }

  Future<void> save(Map<String, dynamic> fields, {int? id}) async {
    final body = jsonEncode(fields);
    final task = id == null
        ? http.post(_url(), headers: _jsonHeaders, body: body)
        : http.patch(_url(id), headers: _jsonHeaders, body: body);
    _expect(await task.timeout(_timeout), id == null ? 201 : 200);
  }

  Future<void> delete(int id) async {
    final res = await http
        .delete(_url(id), headers: _headers)
        .timeout(_timeout);
    _expect(res, 204);
  }

  Map<String, dynamic> _decode(http.Response res) {
    final value = jsonDecode(utf8.decode(res.bodyBytes));
    if (value is Map<String, dynamic>) return value;
    throw const ApiException('Bentuk respons API tidak sesuai.');
  }

  void _expect(http.Response res, int expected) {
    if (res.statusCode == expected) return;
    if (res.statusCode == 422) {
      final errors = _decode(res)['errors'] as Map<String, dynamic>;
      final messages = errors.values.whereType<List>().expand((items) => items);
      throw ApiException('Data tidak valid (422). ${messages.join(' ')}');
    }
    if (res.statusCode == 404) {
      throw const ApiException(
        'Pengaduan atau endpoint tidak ditemukan (404).',
      );
    }
    if (res.statusCode == 409) {
      throw const ApiException(
        'Hanya pengaduan berstatus Diajukan yang dapat diubah atau dihapus (409).',
      );
    }
    throw ApiException('Laravel mengembalikan HTTP ${res.statusCode}.');
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
