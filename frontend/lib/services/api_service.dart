import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Error dari backend atau jaringan, dengan pesan yang siap ditampilkan.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  // Ganti dengan IPv4 laptop kamu (cek lewat `ipconfig`).
  static const String baseUrl = 'http://192.168.1.29:8000/api';
  static const Duration _timeout = Duration(seconds: 15);

  static String? _token;
  static Map<String, dynamic>? _currentUser;

  // Semua request data dijalankan berurutan lewat antrean ini, supaya
  // ulasan/status terakhir selalu sampai ke server sebelum logout atau
  // sebelum riwayat pesanan dimuat ulang.
  static Future<void> _queue = Future.value();

  static String? get token => _token;

  /// Data user dari respons login/register terakhir (nama, email, alamat).
  static Map<String, dynamic>? get currentUser => _currentUser;

  static void setToken(String token) {
    _token = token.isEmpty ? null : token;
  }

  // ---------------------------------------------------------------------
  // Helper internal
  // ---------------------------------------------------------------------

  static Map<String, String> _headers(String? token) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  static Future<T> _enqueue<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await job());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = _headers(token);
    final encoded = body == null ? null : jsonEncode(body);

    try {
      final http.Response res;
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers).timeout(_timeout);
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: encoded)
              .timeout(_timeout);
        case 'PUT':
          res = await http
              .put(uri, headers: headers, body: encoded)
              .timeout(_timeout);
        default:
          throw ApiException('Metode request tidak didukung');
      }
      return _handle(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server tidak merespons. Pastikan server Laravel menyala.',
      );
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server. Pastikan server Laravel menyala '
        'dan alamat IP di ApiService sudah benar.',
      );
    }
  }

  static Map<String, dynamic> _handle(http.Response res) {
    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {
      // Respons bukan JSON, biarkan body kosong.
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw ApiException(_errorMessage(res.statusCode, body));
  }

  static String _errorMessage(int status, Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }
    final message = body['message']?.toString();
    if (message != null && message.isNotEmpty) return message;
    if (status == 401) return 'Sesi berakhir, silakan login ulang.';
    return 'Terjadi kesalahan (kode $status).';
  }

  static void _storeSession(Map<String, dynamic> data) {
    _token = data['token']?.toString();
    final user = data['user'];
    _currentUser = user is Map ? Map<String, dynamic>.from(user) : null;
  }

  // ---------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    _storeSession(data);
    return data;
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    _storeSession(data);
    return data;
  }

  // Login Google di backend belum diimplementasikan.
  static Future<Map<String, dynamic>> loginWithGoogle({
    required String name,
    required String email,
  }) async {
    final data = await _request('POST', '/auth/login', body: {'email': email});
    _storeSession(data);
    return data;
  }

  /// Logout: token lokal langsung dibuang, token di server dicabut setelah
  /// semua data yang masih dikirim (misalnya ulasan) selesai tersimpan.
  static Future<void> logout() {
    final t = _token;
    _token = null;
    _currentUser = null;
    if (t == null || t.isEmpty) return Future.value();

    return _enqueue<void>(() async {
      try {
        await _request('POST', '/auth/logout', token: t);
      } catch (_) {
        // Abaikan: token lokal sudah dibuang.
      }
    });
  }

  // ---------------------------------------------------------------------
  // Profil
  // ---------------------------------------------------------------------

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String address,
  }) {
    final t = _token;
    return _enqueue<Map<String, dynamic>>(() async {
      final data = await _request(
        'PUT',
        '/auth/profile',
        token: t,
        body: {'name': name, 'email': email, 'address': address},
      );
      final user = data['user'];
      if (_token == t && user is Map) {
        _currentUser = Map<String, dynamic>.from(user);
      }
      return data;
    });
  }

  // ---------------------------------------------------------------------
  // Pesanan
  // ---------------------------------------------------------------------

  static Future<List<Map<String, dynamic>>> fetchOrders() {
    final t = _token;
    return _enqueue<List<Map<String, dynamic>>>(() async {
      final data = await _request('GET', '/orders', token: t);
      final list = data['data'];
      if (list is! List) return <Map<String, dynamic>>[];
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    });
  }

  static Future<Map<String, dynamic>> createOrder(
    Map<String, dynamic> payload,
  ) {
    final t = _token;
    return _enqueue<Map<String, dynamic>>(
      () => _request('POST', '/orders', token: t, body: payload),
    );
  }

  static Future<Map<String, dynamic>> updateOrderStatus(
    String code,
    String status, {
    String? paymentMethod,
  }) {
    final t = _token;
    return _enqueue<Map<String, dynamic>>(
      () => _request(
        'PUT',
        '/orders/${Uri.encodeComponent(code)}/status',
        token: t,
        body: {
          'status': status,
          if (paymentMethod != null) 'payment_method': paymentMethod,
        },
      ),
    );
  }

  static Future<Map<String, dynamic>> submitRating(
    String code, {
    required int serviceRating,
    required int petugasRating,
    String? review,
  }) {
    final t = _token;
    return _enqueue<Map<String, dynamic>>(
      () => _request(
        'POST',
        '/orders/${Uri.encodeComponent(code)}/rating',
        token: t,
        body: {
          'service_rating': serviceRating,
          'petugas_rating': petugasRating,
          'review': review,
        },
      ),
    );
  }
}