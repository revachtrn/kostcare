import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/payment_config.dart';
import '../models/models.dart';
import '../services/api_service.dart';

/// Mengatur tab navigasi bawah dan filter layanan.
class NavProvider extends ChangeNotifier {
  int tabIndex = 0;
  String serviceFilter = 'semua'; // 'semua', 'cleaning', 'laundry'

  void setTab(int i) {
    tabIndex = i;
    notifyListeners();
  }

  void openServices([String filter = 'semua']) {
    serviceFilter = filter;
    tabIndex = 1;
    notifyListeners();
  }

  void setFilter(String f) {
    serviceFilter = f;
    notifyListeners();
  }
}

/// Data pengguna yang sedang login (dari backend authentication).
class UserProvider extends ChangeNotifier {
  String name = 'Pengguna';
  String email = '';
  String address = '';
  Uint8List? photoBytes; // foto yang dipilih dari galeri/kamera
  String? photoUrl; // foto dari akun Google
  String? token; // Sanctum token

  String get firstName {
    final first = name.trim().split(' ').first;
    return first.isEmpty ? 'Pengguna' : first;
  }

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  void login(String email, {String? nameFromBackend}) {
    this.email = email;
    token = nameFromBackend != null ? nameFromBackend : '';
    // Nama akan diambil dari backend response, simpan jika ada
    if (nameFromBackend != null && nameFromBackend.isNotEmpty) {
      name = nameFromBackend;
    } else {
      final local = email.split('@').first;
      name = local.isEmpty
          ? 'Pengguna'
          : local[0].toUpperCase() + local.substring(1);
    }
    notifyListeners();
  }

  void register(String name, String email) {
    this.name = name.trim().isEmpty ? 'Pengguna' : name.trim();
    this.email = email;
    notifyListeners();
  }

  void loginWithGoogle({
    required String name,
    required String email,
    String? photoUrl,
  }) {
    this.name = name.trim().isEmpty ? 'Pengguna' : name.trim();
    this.email = email;
    this.photoUrl = photoUrl;
    token = ''; // Google login belum diimplementasikan full di backend
    photoBytes = null;
    notifyListeners();
  }

  void updateProfile(String name, String email) {
    this.name = name.trim().isEmpty ? this.name : name.trim();
    this.email = email;
    notifyListeners();
  }

  void setAddress(String value) {
    address = value.trim();
    notifyListeners();
  }

  void setPhoto(Uint8List bytes) {
    photoBytes = bytes;
    notifyListeners();
  }

  void removePhoto() {
    photoBytes = null;
    photoUrl = null;
    notifyListeners();
  }

  /// Dipakai saat logout.
  void clearProfile() {
    name = 'Pengguna';
    email = '';
    address = '';
    photoBytes = null;
    photoUrl = null;
    token = null;
    notifyListeners();
  }

  /// Hapus token (logout).
  void logout() {
    token = null;
    email = '';
    name = 'Pengguna';
    address = '';
    photoBytes = null;
    photoUrl = null;
    ApiService.setToken(''); // Hapus token dari ApiService
    notifyListeners();
  }
}

/// Daftar pesanan (dari backend API, disinkronkan saat login).
/// Status berjalan otomatis setelah pembayaran, menggantikan peran petugas.
class OrderProvider extends ChangeNotifier {
  OrderProvider({this.onNotify});

  /// Dipanggil saat status berubah, untuk menampilkan pemberitahuan.
  final void Function(String message)? onNotify;

  // Lama tiap tahap (dibuat singkat supaya mudah didemokan).
  // Ubah sesuai kebutuhan, misalnya Duration(minutes: 2).
  static const Duration toOnTheWay = Duration(seconds: 20);
  static const Duration toDone = Duration(seconds: 25);

  final List<Order> _orders = [];
  final List<Timer> _timers = [];
  int _seq = 0;

  List<Order> get orders => List.unmodifiable(_orders);

  List<Order> get active => _orders.where((o) => o.isActive).toList();

  List<Order> get history => _orders.where((o) => !o.isActive).toList();

  String _two(int n) => n.toString().padLeft(2, '0');

  Order create(BookingData data, String method) {
    _seq++;
    final now = DateTime.now();
    final code = 'KC${now.year}${_two(now.month)}${_two(now.day)}${_two(_seq)}';
    final order = Order(
      code: code,
      data: data,
      createdAt: now,
      vaNumber: PaymentConfig.vaFor(_seq),
      paymentMethod: method,
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  void markPaid(Order o) {
    if (o.status != OrderStatus.menungguPembayaran) return;
    o.status = OrderStatus.diproses;
    notifyListeners();
    onNotify?.call('Pembayaran berhasil. Pesanan #${o.code} sedang diproses.');

    _timers.add(Timer(toOnTheWay, () {
      if (o.status != OrderStatus.diproses) return;
      o.status = OrderStatus.dalamPerjalanan;
      notifyListeners();
      onNotify?.call('Petugas sedang menuju lokasi kosmu.');

      _timers.add(Timer(toDone, () {
        if (o.status != OrderStatus.dalamPerjalanan) return;
        o.status = OrderStatus.selesai;
        notifyListeners();
        onNotify?.call(
          'Pesanan #${o.code} selesai! Beri penilaian di tab Riwayat.',
        );
      }));
    }));
  }

  void cancel(Order o) {
    if (o.status == OrderStatus.menungguPembayaran) {
      o.status = OrderStatus.dibatalkan;
      notifyListeners();
    }
  }

  void submitReview(
    Order o, {
    required int serviceRating,
    required int petugasRating,
    String? review,
  }) {
    o.serviceRating = serviceRating;
    o.petugasRating = petugasRating;
    o.review = review?.trim();
    notifyListeners();
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  /// Dipakai saat logout.
  void clear() {
    _cancelTimers();
    _orders.clear();
    _seq = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  /// Fetch orders dari backend API dan isi daftar pesanan.
  /// Panggil setelah login berhasil untuk memuat riwayat pesanan user.
  Future<void> fetchOrders() async {
    try {
      final response = await ApiService.getOrders();

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        if (jsonData['data'] != null) {
          final List<dynamic> ordersList = jsonData['data'];
          _orders.clear();
          for (var orderData in ordersList) {
            final service = Service(
              id: orderData['data']['service']['id'].toString(),
              name: orderData['data']['service']['name'] ?? '',
              category: orderData['data']['service']['category'] ?? 'cleaning',
              shortDesc: orderData['data']['service']['short_desc'] ?? '',
              detailDesc: orderData['data']['service']['detail_desc'] ?? '',
              price: int.parse(orderData['data']['service']['price'].toString()),
              unit: orderData['data']['service']['unit'] ?? 'kamar',
              image: orderData['data']['service']['image'] ?? '',
              includes: List<String>.from(orderData['data']['service']['includes'] ?? []),
              addons: (orderData['data']['service']['addons'] as List<dynamic>?)
                  ?.map((a) => Addon(
                    a['name'] ?? '',
                    int.parse(a['price'].toString()),
                  ))
                  .toList() ??
                  [],
              rating: (orderData['data']['service']['rating'] ?? 0).toDouble(),
              reviewCount: orderData['data']['service']['review_count'] ?? 0,
            );

            final bookingData = BookingData(
              service: service,
              addons: service.addons,
              date: DateTime.tryParse(orderData['data']['date']) ?? DateTime.now(),
              timeSlot: orderData['data']['time_slot'] ?? '',
              petugasPref: orderData['data']['petugas_pref'] ?? 'Bebas' as String?,
              address: orderData['data']['address'] ?? '',
              notes: orderData['data']['notes'] ?? '',
            );

            final order = Order(
              code: orderData['code'] ?? '',
              data: bookingData,
              createdAt: DateTime.tryParse(orderData['data']['created_at']) ?? DateTime.now(),
              vaNumber: orderData['va_number'] ?? '',
              paymentMethod:
                  orderData['payment_method'] ?? 'qris' as String?,
              status: _parseOrderStatus(orderData['status'] ?? 'menungguPembayaran'),
            );
            order.serviceRating = orderData['service_rating']?.toInt();
            order.petugasRating = orderData['petugas_rating']?.toInt();
            order.review = orderData['review'];
            _orders.add(order);
          }
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error fetching orders: $e');
    }
  }

  OrderStatus _parseOrderStatus(String status) {
    switch (status) {
      case 'menungguPembayaran':
        return OrderStatus.menungguPembayaran;
      case 'diproses':
        return OrderStatus.diproses;
      case 'dalamPerjalanan':
        return OrderStatus.dalamPerjalanan;
      case 'selesai':
        return OrderStatus.selesai;
      case 'dibatalkan':
        return OrderStatus.dibatalkan;
      default:
        return OrderStatus.menungguPembayaran;
    }
  }
}