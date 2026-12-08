import '../core/format.dart';
import '../models/models.dart';
import '../models/review.dart';

const dummyReviews = <String, List<Review>>{
  'basic': [
    Review(
      name: 'Fitria Nur',
      date: '10 Nov 2026',
      rating: 5,
      text: 'Petugasnya ramah, datang tepat waktu, dan kerjanya rapi. Recommended banget!',
    ),
    Review(
      name: 'Muhammad F',
      date: '17 Nov 2026',
      rating: 5,
      text: 'Pelayanannya cepat dan hasilnya bersih banget! Kamar jadi lebih rapi dan nyaman. Makasih KostCare!',
    ),
    Review(
      name: 'Thytasnerra',
      date: '25 Nov 2026',
      rating: 4,
      text: 'Lumayan banget, kamar jadi lebih bersih. Cuma agak lama sedikit, tapi masih oke kok!',
    ),
  ],
  'deep': [
    Review(
      name: 'Rina A.',
      date: '8 Nov 2026',
      rating: 5,
      text: 'Sela-sela kamar yang biasanya kotor jadi bersih semua. Puas!',
    ),
    Review(
      name: 'Dimas P.',
      date: '14 Nov 2026',
      rating: 5,
      text: 'Hasilnya rapi dan wangi. Petugasnya teliti.',
    ),
    Review(
      name: 'Salsa M.',
      date: '22 Nov 2026',
      rating: 4,
      text: 'Bersih banget, tapi datangnya agak telat sedikit.',
    ),
  ],
  'kamar_mandi': [
    Review(
      name: 'Bagus T.',
      date: '5 Nov 2026',
      rating: 5,
      text: 'Kerak di lantai hilang, kamar mandi jadi tidak bau lagi.',
    ),
    Review(
      name: 'Nadia R.',
      date: '19 Nov 2026',
      rating: 4,
      text: 'Hasilnya bagus dan cepat selesai.',
    ),
    Review(
      name: 'Ardi S.',
      date: '27 Nov 2026',
      rating: 5,
      text: 'Mantap, kamar mandi kos jadi seperti baru.',
    ),
  ],
  'cuci_piring': [
    Review(
      name: 'Rina A.',
      date: '12 Nov 2026',
      rating: 5,
      text: 'Piring kotor menumpuk langsung beres. Sangat membantu saat sibuk kuliah.',
    ),
    Review(
      name: 'Dimas P.',
      date: '23 Nov 2026',
      rating: 4,
      text: 'Bersih dan rapi, minyaknya hilang semua.',
    ),
  ],
  'lipat': [
    Review(
      name: 'Salsa M.',
      date: '9 Nov 2026',
      rating: 5,
      text: 'Lemari jadi rapi, pakaian mudah dicari.',
    ),
    Review(
      name: 'Bagus T.',
      date: '16 Nov 2026',
      rating: 5,
      text: 'Lipatannya rapi banget dan hemat ruang.',
    ),
    Review(
      name: 'Nadia R.',
      date: '26 Nov 2026',
      rating: 4,
      text: 'Bagus, tinggal tambah pilihan kategori pakaian.',
    ),
  ],
  'setrika': [
    Review(
      name: 'Ardi S.',
      date: '7 Nov 2026',
      rating: 5,
      text: 'Kemeja kerja jadi licin dan siap pakai.',
    ),
    Review(
      name: 'Fitria Nur',
      date: '18 Nov 2026',
      rating: 4,
      text: 'Hasil setrikanya rapi, wanginya enak.',
    ),
    Review(
      name: 'Muhammad F',
      date: '28 Nov 2026',
      rating: 5,
      text: 'Cepat dan rapi, sangat membantu.',
    ),
  ],
};

/// Ulasan untuk satu layanan: ulasan milikmu (dari pesanan) + ulasan contoh.
List<Review> reviewsFor(String serviceId, List<Order> orders) {
  final mine = <Review>[
    for (final o in orders)
      if (o.data.service.id == serviceId && o.isReviewed)
        Review(
          name: 'Kamu',
          // "Rab, 26 Nov 2026" -> "26 Nov 2026"
          date: tanggalLengkap(o.createdAt).substring(5),
          rating: o.serviceRating!,
          text: (o.review ?? '').trim(),
        ),
  ];
  return [...mine, ...(dummyReviews[serviceId] ?? const <Review>[])];
}