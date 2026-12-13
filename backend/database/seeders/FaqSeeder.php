<?php

namespace Database\Seeders;

use App\Models\Faq;
use Illuminate\Database\Seeder;

class FaqSeeder extends Seeder
{
    public function run(): void
    {
        $faqs = [
            [
                'title' => 'Pembatalan pesanan',
                'keywords' => json_encode(['batal', 'cancel', 'refund', 'pembatalan']),
                'answer' => 'Pesanan yang belum dibayar akan dibatalkan otomatis jika melewati batas waktu pembayaran 15 menit. Pembatalan untuk pesanan yang sudah dibayar belum tersedia di versi ini.',
                'sort' => 1,
            ],
            [
                'title' => 'Metode pembayaran',
                'keywords' => json_encode(['bayar', 'pembayaran', 'qris', 'va', 'bca', 'transfer']),
                'answer' => 'Kamu bisa membayar dengan:
• QRIS: scan kode QR dari e-wallet atau mobile banking.
• Virtual Account BCA: salin nomor VA lalu bayar lewat m-BCA atau ATM.

Batas waktu pembayaran 15 menit. Setelah membayar, ketuk Cek Status Pembayaran.',
                'sort' => 2,
            ],
            [
                'title' => 'Rating dan ulasan',
                'keywords' => json_encode(['rating', 'ulasan', 'review', 'nilai', 'bintang']),
                'answer' => 'Setelah layanan selesai, halaman penilaian akan terbuka. Kamu bisa memberi bintang untuk petugas dan layanan, serta menulis ulasan (opsional).

Pesanan yang belum dinilai bisa dinilai dari tab Riwayat. Ulasan terlihat di halaman Rating & Review tiap layanan.',
                'sort' => 3,
            ],
            [
                'title' => 'Jadwal dan petugas',
                'keywords' => json_encode(['jadwal', 'waktu', 'petugas', 'jam', 'tiba']),
                'answer' => 'Kamu bisa memilih tanggal dan jam saat booking (tersedia pukul 08.00 sampai 17.00). Preferensi petugas bisa perempuan, laki-laki, atau bebas.

Estimasi tiba petugas sekitar 15 menit setelah jam mulai, dan terlihat di tab Pesanan.',
                'sort' => 4,
            ],
            [
                'title' => 'Harga layanan',
                'keywords' => json_encode(['harga', 'biaya', 'tarif', 'berapa']),
                'answer' => 'Daftar harga layanan:
• Basic Clean: Rp 75.000 / kamar
• Deep Clean: Rp 120.000 / kamar
• Kamar Mandi: Rp 60.000 / kamar mandi
• Cuci Piring: Rp 30.000 / sesi
• Lipat Pakaian: Rp 25.000 / keranjang
• Setrika Pakaian: Rp 35.000 / keranjang

Add-on dihitung terpisah dan terlihat di halaman detail layanan.',
                'sort' => 5,
            ],
            [
                'title' => 'Cara memesan layanan',
                'keywords' => json_encode(['pesan', 'order', 'booking', 'layanan']),
                'answer' => 'Cara memesan layanan:
1. Buka tab Layanan dan pilih layanan.
2. Pilih add-on bila perlu, lalu ketuk Pesan Sekarang.
3. Isi tanggal, jam, preferensi petugas, dan alamat kos.
4. Cek ringkasan di Checkout, pilih metode pembayaran, lalu bayar.
5. Pantau status pesananmu di tab Pesanan.',
                'sort' => 6,
            ],
            [
                'title' => 'Hubungi customer service',
                'keywords' => json_encode(['hubungi', 'kontak', 'cs', 'admin', 'customer']),
                'answer' => 'Chat langsung dengan customer service belum tersedia di versi ini. Silakan pilih salah satu topik bantuan atau ketik pertanyaanmu.',
                'sort' => 7,
            ],
        ];

        foreach ($faqs as $faqData) {
            Faq::create($faqData);
        }
    }
}