import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import 'file_stub.dart'
    if (dart.library.io) 'file_io.dart';

// ─── Secure token store ───────────────────────────────────────────────────────
class _Store {
  static const _s = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static Future<String?> token()         => _s.read(key: 'jwt');
  static Future<void> saveToken(String t) => _s.write(key: 'jwt', value: t);
  static Future<void> clear()            => _s.deleteAll();
}

// ─── Exceptions ───────────────────────────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int code;
  const ApiException(this.message, this.code);
  bool get isUnauthorized => code == 401;
  @override String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException() : super('No internet connection.', 0);
}

// ─── Admin API Service ────────────────────────────────────────────────────────
class AdminApi {
  // ─── 401 global callback ───────────────────────────────────────────────────
  static void Function()? _on401Cb;
  static void on401(void Function() cb) => _on401Cb = cb;

  static String get base => AppConfig.baseUrl;

  static Future<bool>   isLoggedIn() async => (await _Store.token()) != null;
  static Future<void>   logout()           => _Store.clear();

  static Future<Map<String, String>> _h({bool auth = true}) async {
    final h = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final t = await _Store.token();
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  static Future<Map<String, dynamic>> _run(
      Future<http.Response> Function() fn) async {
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
    catch (_) { throw ApiException('Bad server response.', res.statusCode); }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    if (res.statusCode == 401) _on401Cb?.call();
    throw ApiException(
      body['message'] as String? ?? 'Error ${res.statusCode}',
      res.statusCode,
    );
  }

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static Future<void> login(String username, String password) async {
    final h = await _h(auth: false);
    final body = await _run(() => http.post(
      Uri.parse('$base/admin/login'),
      headers: h,
      body: jsonEncode({'username': username, 'password': password}),
    ));
    await _Store.saveToken(body['token'] as String);
  }

  static Future<Map<String, dynamic>?> me() async {
    final h = await _h();
    try {
      final body = await _run(() => http.get(Uri.parse('$base/admin/me'), headers: h));
      return body['admin'] as Map<String, dynamic>?;
    } catch (_) { return null; }
  }

  static Future<void> changePassword(String current, String next) async {
    final h = await _h();
    await _run(() => http.post(
      Uri.parse('$base/admin/change-password'),
      headers: h,
      body: jsonEncode({'currentPassword': current, 'newPassword': next}),
    ));
  }

  // ── Designs ──────────────────────────────────────────────────────────────────
  static Future<List<Design>> getDesigns({String? category}) async {
    final uri = Uri.parse('$base/designs'
        '${category != null ? '?category=$category' : ''}');
    final body = await _run(() => http.get(uri, headers: {'Accept': 'application/json'}));
    return (body['data'] as List).map((d) => Design.fromJson(d)).toList();
  }

  static Future<Design> uploadDesign(Map<String, String> fields, dynamic image) async {
    final token = await _Store.token();
    final req = http.MultipartRequest('POST', Uri.parse('$base/designs'));
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    fields.forEach((k, v) => req.fields[k] = v);

    if (isWeb) {
      final bytes = await (image as dynamic).readAsBytes();
      final name  = (image as dynamic).name ?? 'upload.jpg';
      final ext   = name.split('.').last.toLowerCase();
      final mime  = ext == 'png' ? 'image/png' : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
      
      req.files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: name,
        contentType: MediaType.parse(mime),
      ));
    } else {
      req.files.add(await http.MultipartFile.fromPath(
        'image',
        (image as dynamic).path as String,
      ));
    }

    final streamed = await req.send().timeout(AppConfig.uploadTimeout);
    final res = await http.Response.fromStream(streamed);
    final body = await _run(() async => res);
    return Design.fromJson(body['data']);
  }

  static Future<void> deleteDesign(String id) async {
    final h = await _h();
    await _run(() => http.delete(Uri.parse('$base/designs/$id'), headers: h));
  }

  // ── Custom Orders ─────────────────────────────────────────────────────────────
  static Future<List<CustomOrder>> getOrders({String? status}) async {
    final uri = Uri.parse('$base/custom-orders'
        '${status != null ? '?status=$status' : ''}');
    final h = await _h();
    final body = await _run(() => http.get(uri, headers: h));
    return (body['data'] as List).map((o) => CustomOrder.fromJson(o)).toList();
  }

  static Future<void> updateOrderStatus(
      String id, String status, String adminResponse) async {
    final h = await _h();
    await _run(() => http.patch(
      Uri.parse('$base/custom-orders/$id/status'),
      headers: h,
      body: jsonEncode({'status': status, 'adminResponse': adminResponse}),
    ));
  }

  // Alias used in orders_screen.dart
  static Future<void> updateStatus(String id, String status, String response) =>
      updateOrderStatus(id, status, response);

  // ── Inquiries ─────────────────────────────────────────────────────────────────
  static Future<List<Inquiry>> getInquiries() async {
    final h = await _h();
    final body = await _run(() => http.get(Uri.parse('$base/inquiries'), headers: h));
    return (body['data'] as List).map((i) => Inquiry.fromJson(i)).toList();
  }

  static Future<void> markRead(String id) async {
    final h = await _h();
    await _run(() => http.patch(
        Uri.parse('$base/inquiries/$id/read'), headers: h));
  }

  static Future<void> deleteInquiry(String id) async {
    final h = await _h();
    await _run(
        () => http.delete(Uri.parse('$base/inquiries/$id'), headers: h));
  }

  // ── Stats (dashboard) ─────────────────────────────────────────────────────────
  static Future<Map<String, int>> getDashboardStats() async {
    final results = await Future.wait([
      getOrders(),
      getInquiries(),
      getDesigns(),
    ]);
    final orders    = results[0] as List<CustomOrder>;
    final inquiries = results[1] as List<Inquiry>;
    final designs   = results[2] as List<Design>;
    return {
      'totalOrders':    orders.length,
      'pendingOrders':  orders.where((o) => o.status == 'Pending').length,
      'unreadInquiries': inquiries.where((i) => !i.isRead).length,
      'totalDesigns':   designs.length,
    };
  }

  // ── Image URL ────────────────────────────────────────────────────────────────
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '${AppConfig.serverRoot}$path';
  }
}

