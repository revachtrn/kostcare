import 'dart:async';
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
  UserProvider({this.onNotify});

  /// Dipanggil saat penyimpanan ke server gagal (ditampilkan sebagai snackbar).
  final void Function(String message)? onNotify;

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

  /// Ambil nama, email, dan alamat dari data user yang dikirim backend.
  void _applyBackendUser(Map<String, dynamic>? u) {
    if (u == null) return;
    final backendName = u['name']?.toString().trim() ?? '';
    if (backendName.isNotEmpty) name = backendName;
    final backendEmail = u['email']?.toString() ?? '';
    if (backendEmail.isNotEmpty) email = backendEmail;
    address = u['address']?.toString() ?? '';
  }

  void login(String email, {String? nameFromBackend}) {
    this.email = email;
    token = ApiService.token;
    if (nameFromBackend != null && nameFromBackend.isNotEmpty) {
      name = nameFromBackend;
    } else {
      final local = email.split('@').first;
      name = local.isEmpty
          ? 'Pengguna'
          : local[0].toUpperCase() + local.substring(1);
    }
    address = '';
    photoBytes = null;
    photoUrl = null;
    _applyBackendUser(ApiService.currentUser);
    notifyListeners();
  }

  void register(String name, String email) {
    this.name = name.trim().isEmpty ? 'Pengguna' : name.trim();
    this.email = email;
    token = ApiService.token;
    address = '';
    photoBytes = null;
    photoUrl = null;
    _applyBackendUser(ApiService.currentUser);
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

  /// Simpan nama & email ke backend. Jika gagal, nilai lama dikembalikan.
  Future<void> updateProfile(String name, String email) async {
    final oldName = this.name;
    final oldEmail = this.email;
    this.name = name.trim().isEmpty ? this.name : name.trim();
    this.email = email;
    notifyListeners();

    if (!isLoggedIn) return;
    final session = token;
    try {
      final data = await ApiService.updateProfile(
        name: this.name,
        email: this.email,
        address: address,
      );
      if (token != session) return;
      final u = data['user'];
      if (u is Map) {
        _applyBackendUser(Map<String, dynamic>.from(u));
        notifyListeners();
      }
    } catch (e) {
      if (token != session) return;
      this.name = oldName;
      this.email = oldEmail;
      notifyListeners();
      onNotify?.call('Gagal menyimpan profil: $e');
    }
  }

  /// Simpan alamat ke backend. Jika gagal, alamat lama dikembalikan.
  Future<void> setAddress(String value) async {
    final oldAddress = address;
    address = value.trim();
    notifyListeners();

    if (!isLoggedIn) return;
    final session = token;
    try {
      await ApiService.updateProfile(
        name: name,
        email: email,
        address: address,
      );
    } catch (e) {
      if (token != session) return;
      address = oldAddress;
      notifyListeners();
      onNotify?.call('Gagal menyimpan alamat: $e');
    }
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

  /// Dipakai saat logout. Token di server dicabut setelah semua data
  /// yang masih dikirim (misalnya ulasan) selesai tersimpan.
  void clearProfile() {
    unawaited(ApiService.logout());
    name = 'Pengguna';
    email = '';
    address = '';
    photoBytes = null;
    photoUrl = null;
    token = null;
    notifyListeners();
  }

  /// Hapus token (logout).
  void logout() => clearProfile();
}

/// Daftar pesanan (disimpan di backend, dimuat ulang saat login).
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

  // ---------------------------------------------------------------------
  // Sinkronisasi ke backend
  // ---------------------------------------------------------------------

  Future<void> _sync(
    Future<dynamic> Function() job,
    String what, {
    bool notifyUser = true,
  }) async {
    try {
      await job();
    } catch (e) {
      debugPrint('Gagal $what: $e');
      if (notifyUser) onNotify?.call('Gagal $what: $e');
    }
  }

  void _syncStatus(Order o) {
    _sync(
      () => ApiService.updateOrderStatus(
        o.code,
        o.status.name,
        paymentMethod: o.paymentMethod,
      ),
      'memperbarui status pesanan',
      notifyUser: false,
    );
  }

  Map<String, dynamic> _toPayload(Order o) {
    final d = o.data.date;
    return {
      'code': o.code,
      'service': _serviceToMap(o.data.service),
      'addons': o.data.addons
          .map((a) => {'name': a.name, 'price': a.price})
          .toList(),
      'schedule_date': '${d.year}-${_two(d.month)}-${_two(d.day)}',
      'schedule_time_slot': o.data.timeSlot,
      'petugas_pref': o.data.petugasPref,
      'address': o.data.address,
      'notes': o.data.notes,
      'total': o.data.total,
      'payment_method': o.paymentMethod,
      'va_number': o.vaNumber,
    };
  }

  // ---------------------------------------------------------------------
  // Aksi pesanan
  // ---------------------------------------------------------------------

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
    _sync(
      () => ApiService.createOrder(_toPayload(order)),
      'menyimpan pesanan ke server',
    );
    return order;
  }

  void markPaid(Order o) {
    if (o.status != OrderStatus.menungguPembayaran) return;
    o.status = OrderStatus.diproses;
    notifyListeners();
    _syncStatus(o);
    onNotify?.call('Pembayaran berhasil. Pesanan #${o.code} sedang diproses.');
    _scheduleProgress(o);
  }

  /// Menjalankan tahap berikutnya sesuai status pesanan saat ini.
  void _scheduleProgress(Order o) {
    if (o.status == OrderStatus.diproses) {
      _timers.add(Timer(toOnTheWay, () {
        if (o.status != OrderStatus.diproses) return;
        o.status = OrderStatus.dalamPerjalanan;
        notifyListeners();
        _syncStatus(o);
        onNotify?.call('Petugas sedang menuju lokasi kosmu.');
        _scheduleProgress(o);
      }));
    } else if (o.status == OrderStatus.dalamPerjalanan) {
      _timers.add(Timer(toDone, () {
        if (o.status != OrderStatus.dalamPerjalanan) return;
        o.status = OrderStatus.selesai;
        notifyListeners();
        _syncStatus(o);
        onNotify?.call(
          'Pesanan #${o.code} selesai! Beri penilaian di tab Riwayat.',
        );
      }));
    }
  }

  void cancel(Order o) {
    if (o.status == OrderStatus.menungguPembayaran) {
      o.status = OrderStatus.dibatalkan;
      notifyListeners();
      _syncStatus(o);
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
    _sync(
      () => ApiService.submitRating(
        o.code,
        serviceRating: serviceRating,
        petugasRating: petugasRating,
        review: o.review,
      ),
      'menyimpan ulasan ke server',
    );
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

  /// Muat pesanan milik user yang login dari backend.
  /// Dipanggil setelah login berhasil.
  Future<void> fetchOrders() async {
    final session = ApiService.token;
    try {
      final list = await ApiService.fetchOrders();
      if (ApiService.token != session) return; // sudah logout / ganti akun
      _cancelTimers();
      _orders
        ..clear()
        ..addAll(list.map(_orderFromMap));
      _seq = _orders.length;
      notifyListeners();
      // Lanjutkan pesanan yang masih berjalan saat user logout sebelumnya.
      for (final o in _orders) {
        _scheduleProgress(o);
      }
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      if (ApiService.token != session) return;
      onNotify?.call('Gagal memuat riwayat pesanan: $e');
    }
  }

  Order _orderFromMap(Map<String, dynamic> m) {
    final serviceMap = m['service'] is Map
        ? Map<String, dynamic>.from(m['service'] as Map)
        : <String, dynamic>{};

    final booking = BookingData(
      service: _serviceFromMap(serviceMap),
      addons: _addonsFromList(m['addons']),
      date: DateTime.tryParse(m['schedule_date']?.toString() ?? '') ??
          DateTime.now(),
      timeSlot: m['schedule_time_slot']?.toString() ?? '',
      petugasPref: m['petugas_pref']?.toString() ?? 'Bebas',
      address: m['address']?.toString() ?? '',
      notes: m['notes']?.toString() ?? '',
    );

    final order = Order(
      code: m['code']?.toString() ?? '',
      data: booking,
      createdAt:
          DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
      vaNumber: m['va_number']?.toString() ?? '',
      paymentMethod: m['payment_method']?.toString() ?? 'qris',
      status: _parseOrderStatus(m['status']?.toString()),
    );
    order.serviceRating =
        m['service_rating'] == null ? null : _toInt(m['service_rating']);
    order.petugasRating =
        m['petugas_rating'] == null ? null : _toInt(m['petugas_rating']);
    order.review = m['review']?.toString();
    return order;
  }

  OrderStatus _parseOrderStatus(String? status) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => OrderStatus.menungguPembayaran,
    );
  }
}

// -----------------------------------------------------------------------
// Helper konversi data layanan <-> JSON
// -----------------------------------------------------------------------

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v') ?? 0;
}

double _toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('$v') ?? 0;
}

List<Addon> _addonsFromList(dynamic list) {
  if (list is! List) return <Addon>[];
  return list
      .whereType<Map>()
      .map((a) => Addon(a['name']?.toString() ?? '', _toInt(a['price'])))
      .toList();
}

Map<String, dynamic> _serviceToMap(Service s) => {
      'id': s.id,
      'name': s.name,
      'category': s.category,
      'short_desc': s.shortDesc,
      'detail_desc': s.detailDesc,
      'price': s.price,
      'unit': s.unit,
      'image': s.image,
      'includes': s.includes,
      'addons': s.addons.map((a) => {'name': a.name, 'price': a.price}).toList(),
      'rating': s.rating,
      'review_count': s.reviewCount,
    };

Service _serviceFromMap(Map<String, dynamic> m) => Service(
      id: m['id']?.toString() ?? '',
      name: m['name']?.toString() ?? '',
      category: m['category']?.toString() ?? 'cleaning',
      shortDesc: m['short_desc']?.toString() ?? '',
      detailDesc: m['detail_desc']?.toString() ?? '',
      price: _toInt(m['price']),
      unit: m['unit']?.toString() ?? 'kamar',
      image: m['image']?.toString() ?? '',
      includes: (m['includes'] is List)
          ? (m['includes'] as List).map((e) => e.toString()).toList()
          : <String>[],
      addons: _addonsFromList(m['addons']),
      rating: _toDouble(m['rating']),
      reviewCount: _toInt(m['review_count']),
    );