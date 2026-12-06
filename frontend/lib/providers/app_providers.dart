import 'package:flutter/foundation.dart';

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
}