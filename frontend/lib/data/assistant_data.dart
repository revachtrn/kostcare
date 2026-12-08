import '../core/format.dart';
import 'dummy_data.dart';

class FaqTopic {
  final String title;
  final List<String> keywords;
  final String answer;

  const FaqTopic({
    required this.title,
    required this.keywords,
    required this.answer,
  });
}

final String _priceList = dummyServices
    .map((s) => '• ${s.name}: ${rupiah(s.price)} / ${s.unit}')
    .join('\n');

/// Urutan penting: topik yang lebih spesifik ada di atas.
final List<FaqTopic> faqTopics = [
  FaqTopic(
    title: 'Pembatalan pesanan',
    keywords: ['batal', 'cancel', 'refund', 'pembatalan'],
    answer:
        'Pesanan yang belum dibayar akan dibatalkan otomatis jika melewati batas waktu pembayaran 15 menit. Pembatalan untuk pesanan yang sudah dibayar belum tersedia di versi ini.',
  ),
  FaqTopic(
    title: 'Metode pembayaran',
    keywords: ['bayar', 'pembayaran', 'qris', 'va', 'bca', 'transfer'],
    answer:
        'Kamu bisa membayar dengan:\n• QRIS: scan kode QR dari e-wallet atau mobile banking.\n• Virtual Account BCA: salin nomor VA lalu bayar lewat m-BCA atau ATM.\n\nBatas waktu pembayaran 15 menit. Setelah membayar, ketuk Cek Status Pembayaran.',
  ),
  FaqTopic(
    title: 'Rating dan ulasan',
    keywords: ['rating', 'ulasan', 'review', 'nilai', 'bintang'],
    answer:
        'Setelah layanan selesai, halaman penilaian akan terbuka. Kamu bisa memberi bintang untuk petugas dan layanan, serta menulis ulasan (opsional).\n\nPesanan yang belum dinilai bisa dinilai dari tab Riwayat. Ulasan terlihat di halaman Rating & Review tiap layanan.',
  ),
  FaqTopic(
    title: 'Jadwal dan petugas',
    keywords: ['jadwal', 'waktu', 'petugas', 'jam', 'tiba'],
    answer:
        'Kamu bisa memilih tanggal dan jam saat booking (tersedia pukul 08.00 sampai 17.00). Preferensi petugas bisa perempuan, laki-laki, atau bebas.\n\nEstimasi tiba petugas sekitar 15 menit setelah jam mulai, dan terlihat di tab Pesanan.',
  ),
  FaqTopic(
    title: 'Harga layanan',
    keywords: ['harga', 'biaya', 'tarif', 'berapa'],
    answer:
        'Daftar harga layanan:\n$_priceList\n\nAdd-on dihitung terpisah dan terlihat di halaman detail layanan.',
  ),
  FaqTopic(
    title: 'Cara memesan layanan',
    keywords: ['pesan', 'order', 'booking', 'layanan'],
    answer:
        'Cara memesan layanan:\n1. Buka tab Layanan dan pilih layanan.\n2. Pilih add-on bila perlu, lalu ketuk Pesan Sekarang.\n3. Isi tanggal, jam, preferensi petugas, dan alamat kos.\n4. Cek ringkasan di Checkout, pilih metode pembayaran, lalu bayar.\n5. Pantau status pesananmu di tab Pesanan.',
  ),
  FaqTopic(
    title: 'Hubungi customer service',
    keywords: ['hubungi', 'kontak', 'cs', 'admin', 'customer'],
    answer:
        'Chat langsung dengan customer service belum tersedia di versi ini. Silakan pilih salah satu topik bantuan atau ketik pertanyaanmu.',
  ),
];

const String assistantFallback =
    'Maaf, saya belum mengerti pertanyaanmu. Coba pilih salah satu topik bantuan di bawah, atau tulis dengan kata kunci seperti "bayar", "jadwal", atau "harga".';

/// Mencari jawaban berdasarkan kata kunci pada pesan pengguna.
String assistantReply(String input) {
  final q = input.toLowerCase();
  for (final t in faqTopics) {
    if (t.keywords.any((k) => q.contains(k))) return t.answer;
  }
  return assistantFallback;
}