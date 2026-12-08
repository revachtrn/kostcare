import 'package:flutter/foundation.dart';
import '../models/models.dart';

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

/// Data pengguna yang sedang login (sementara, belum dari backend).
class UserProvider extends ChangeNotifier {
  String name = 'Pengguna';
  String email = '';
  String address = '';

  String get firstName {
    final first = name.trim().split(' ').first;
    return first.isEmpty ? 'Pengguna' : first;
  }

  void login(String email) {
    this.email = email;
    final local = email.split('@').first;
    name = local.isEmpty
        ? 'Pengguna'
        : local[0].toUpperCase() + local.substring(1);
    notifyListeners();
  }

  void register(String name, String email) {
    this.name = name.trim().isEmpty ? 'Pengguna' : name.trim();
    this.email = email;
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
}

/// Daftar pesanan (sementara disimpan di memori, belum dari backend).
class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = [];
  int _seq = 0;

  List<Order> get orders => List.unmodifiable(_orders);

  List<Order> get active => _orders.where((o) => o.isActive).toList();

  List<Order> get history => _orders.where((o) => !o.isActive).toList();

  String _two(int n) => n.toString().padLeft(2, '0');

  Order create(BookingData data, String method) {
    _seq++;
    final now = DateTime.now();
    final code = 'KC${now.year}${_two(now.month)}${_two(now.day)}${_two(_seq)}';
    final va = '8077 7081 ${(2300 + _seq).toString().padLeft(4, '0')} 6789';
    final order = Order(
      code: code,
      data: data,
      createdAt: now,
      vaNumber: va,
      paymentMethod: method,
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  void markPaid(Order o) {
    if (o.status == OrderStatus.menungguPembayaran) {
      o.status = OrderStatus.diproses;
      notifyListeners();
    }
  }

  /// Hanya untuk demo: menggantikan peran petugas.
  void advance(Order o) {
    if (o.status == OrderStatus.diproses) {
      o.status = OrderStatus.dalamPerjalanan;
    } else if (o.status == OrderStatus.dalamPerjalanan) {
      o.status = OrderStatus.selesai;
    }
    notifyListeners();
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

  /// Dipakai saat logout.
  void clear() {
    _orders.clear();
    _seq = 0;
    notifyListeners();
  }
}