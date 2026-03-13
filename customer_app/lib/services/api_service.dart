import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';
import 'file_stub.dart'
    if (dart.library.io) 'file_io.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);
  bool get isNetworkError => statusCode == 0;
  @override String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException() : super('No internet connection.', 0);
}

/// Public-facing API service — no authentication, no admin methods
class ApiService {
  static const _headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};

  static Future<Map<String, dynamic>> _run(Future<http.Response> Function() fn) async {
    http.Response res;
    try {
      res = await fn().timeout(AppConfig.receiveTimeout);
    } on Exception catch (e) {
      if (e.toString().contains('SocketException')) throw const NetworkException();
      if (e is TimeoutException) throw const ApiException('Request timed out.', 408);
      rethrow;
    }

    Map<String, dynamic> body;
    try { body = jsonDecode(res.body); }
    catch (_) { throw ApiException('Invalid server response.', res.statusCode); }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw ApiException(body['message'] ?? 'An error occurred.', res.statusCode);
  }

  // ── Designs ──────────────────────────────────────────────────────────────────
  static Future<List<Design>> getDesigns({String? category}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/designs'
        '${category != null ? '?category=$category' : ''}');
    final body = await _run(() => http.get(uri, headers: _headers)
        .timeout(AppConfig.connectTimeout));
    return (body['data'] as List).map((d) => Design.fromJson(d)).toList();
  }

  // ── Inquiries ─────────────────────────────────────────────────────────────────
  static Future<void> submitInquiry({
    required String fullName, required String email,
    String? phone, required String message, String? selectedDesignId,
  }) async {
    await _run(() => http.post(
      Uri.parse('${AppConfig.baseUrl}/inquiries'),
      headers: _headers,
      body: jsonEncode({'fullName': fullName, 'email': email,
        'phone': phone, 'message': message, 'selectedDesignId': selectedDesignId}),
    ));
  }

  // ── Custom Orders ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> submitCustomOrder(
      Map<String, String> fields, dynamic referenceImage) async {
    final req = http.MultipartRequest(
        'POST', Uri.parse('${AppConfig.baseUrl}/custom-orders'));
    fields.forEach((k, v) { if (v.isNotEmpty) req.fields[k] = v; });
    if (referenceImage != null) {
      if (isWeb) {
        final bytes = await (referenceImage as dynamic).readAsBytes();
        req.files.add(http.MultipartFile.fromBytes(
            'referenceImage', bytes, filename: (referenceImage as dynamic).name));
      } else {
        req.files.add(await http.MultipartFile.fromPath(
            'referenceImage', (referenceImage as dynamic).path as String));
      }
    }
    final streamed = await req.send().timeout(AppConfig.uploadTimeout);
    final res = await http.Response.fromStream(streamed);
    return _run(() async => res);
  }

  static Future<List<CustomOrder>> trackOrders({String? email, String? orderId}) async {
    final params = <String, String>{};
    if (email != null)   params['email']   = email;
    if (orderId != null) params['orderId'] = orderId;
    final uri = Uri.parse('${AppConfig.baseUrl}/custom-orders/track')
        .replace(queryParameters: params);
    final body = await _run(() => http.get(uri, headers: _headers));
    return (body['data'] as List).map((o) => CustomOrder.fromJson(o)).toList();
  }

  // ── Image URL helper ──────────────────────────────────────────────────────────
  // Converts /uploads/designs/file.jpg → http://server/uploads/designs/file.jpg
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '${AppConfig.serverRoot}$path';
  }
}
