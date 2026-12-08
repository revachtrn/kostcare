class Addon {
  final String name;
  final int price;

  const Addon(this.name, this.price);
}

class Service {
  final String id;
  final String name;
  final String category; // 'cleaning' atau 'laundry'
  final String shortDesc;
  final String detailDesc;
  final int price;
  final String unit;
  final String image;
  final List<String> includes;
  final List<Addon> addons;
  final double rating;
  final int reviewCount;

  const Service({
    required this.id,
    required this.name,
    required this.category,
    required this.shortDesc,
    required this.detailDesc,
    required this.price,
    required this.unit,
    required this.image,
    required this.includes,
    required this.addons,
    required this.rating,
    required this.reviewCount,
  });
}

class Article {
  final String title;
  final int readMinutes;
  final String image;
  final List<String> content;

  const Article({
    required this.title,
    required this.readMinutes,
    required this.image,
    required this.content,
  });
}

enum OrderStatus {
  menungguPembayaran,
  diproses,
  dalamPerjalanan,
  selesai,
  dibatalkan,
}

/// Data hasil pengisian halaman Booking.
class BookingData {
  final Service service;
  final List<Addon> addons;
  final DateTime date;
  final String timeSlot; // contoh: "09.00 - 11.00"
  final String petugasPref; // 'Perempuan', 'Laki-laki', 'Bebas'
  final String address;
  final String notes;

  const BookingData({
    required this.service,
    required this.addons,
    required this.date,
    required this.timeSlot,
    required this.petugasPref,
    required this.address,
    required this.notes,
  });

  int get total =>
      service.price + addons.fold<int>(0, (sum, a) => sum + a.price);
}

class Order {
  final String code;
  final BookingData data;
  final DateTime createdAt;
  final String vaNumber;
  String paymentMethod; // 'qris' atau 'va'
  OrderStatus status;
  int? serviceRating;
  int? petugasRating;
  String? review;

  Order({
    required this.code,
    required this.data,
    required this.createdAt,
    required this.vaNumber,
    required this.paymentMethod,
    this.status = OrderStatus.menungguPembayaran,
  });

  bool get isActive =>
      status != OrderStatus.selesai && status != OrderStatus.dibatalkan;

  bool get isReviewed => serviceRating != null;

  /// Estimasi tiba: 15 menit setelah jam mulai.
  String get estimate {
    final start = data.timeSlot.split(' - ').first;
    return '${start.substring(0, 2)}.15';
  }
}