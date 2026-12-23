import 'dart:convert';

import 'package:http/http.dart' as http;

import '../crypto/encrypt_decrypt.dart';
import '../storage/session_store.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this._store, {http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final SessionStore _store;
  final http.Client _http;

  Future<Uri> _uri(String path) async {
    final base = await _store.apiUrl();
    return Uri.parse('$base$path');
  }

  Future<Map<String, String>> _authHeaders({bool jsonContent = true}) async {
    final token = await _store.accessToken();
    return {
      'Authorization': 'Bearer $token',
      if (jsonContent) 'Content-Type': 'application/json',
    };
  }

  String decryptRaw(Map<String, dynamic> body) {
    return EncryptDecrypt.decrypt(body['enc_data'].toString());
  }

  Map<String, dynamic> decryptEnvelope(Map<String, dynamic> body) {
    return json.decode(decryptRaw(body)) as Map<String, dynamic>;
  }

  Future<http.Response> getHealth() async {
    return _http.get(await _uri('/api/health/check'));
  }

  Future<String> postEncryptedRaw(
    String path,
    Map<String, dynamic> payload, {
    bool auth = false,
  }) async {
    final headers = auth
        ? await _authHeaders()
        : <String, String>{'Content-Type': 'application/json'};
    final body = json.encode({
      'enc_data': EncryptDecrypt.encrypt(json.encode(payload)),
    });
    final response =
        await _http.post(await _uri(path), headers: headers, body: body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('HTTP ${response.statusCode}');
    }
    final decoded = json.decode(response.body) as Map<String, dynamic>;
    return decryptRaw(decoded);
  }

  Future<Map<String, dynamic>> postEncrypted(
    String path,
    Map<String, dynamic> payload, {
    bool auth = false,
  }) async {
    final raw = await postEncryptedRaw(path, payload, auth: auth);
    return json.decode(raw) as Map<String, dynamic>;
  }

  Future<void> postEncryptedHttpSuccess(
    String path,
    Map<String, dynamic> payload, {
    bool auth = false,
  }) async {
    final headers = auth
        ? await _authHeaders()
        : <String, String>{'Content-Type': 'application/json'};
    final body = json.encode({
      'enc_data': EncryptDecrypt.encrypt(json.encode(payload)),
    });
    final response =
        await _http.post(await _uri(path), headers: headers, body: body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('HTTP ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> postNull(String path) async {
    final response = await _http.post(
      await _uri(path),
      headers: await _authHeaders(jsonContent: false),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('HTTP ${response.statusCode}');
    }
    final decoded = json.decode(response.body) as Map<String, dynamic>;
    return decryptEnvelope(decoded);
  }
}

int statusCodeOf(Map<String, dynamic> decrypted) {
  final status = decrypted['status'];
  if (status is Map && status['code'] != null) {
    return int.parse(status['code'].toString());
  }
  return 0;
}

String messageOf(Map<String, dynamic> decrypted) {
  final data = decrypted['data'];
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  return '';
}

List<dynamic> dataListOf(Map<String, dynamic> decrypted) {
  final data = decrypted['data'];
  if (data is List) {
    return data;
  }
  return const [];
}
