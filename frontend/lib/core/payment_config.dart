/// Data pembayaran. Isi dengan rekeningmu sendiri (lihat petunjuk di chat).
class PaymentConfig {
  /// Nama yang tampil di kartu QRIS.
  static const String merchantName = 'KostCare Indonesia';

  static const String bankName = 'BCA';
  static const String accountNumber = 'ISI_NOMOR_REKENING';
  static const String accountHolder = 'ISI_NAMA_PEMILIK_REKENING';

  /// 5 digit awal nomor Virtual Account (simulasi).
  static const String vaPrefix = '80777';

  /// Kalau punya gambar QRIS sendiri (dari m-banking atau e-wallet), simpan di
  /// assets/images/qris_saya.png. Kalau file tidak ada, aplikasi membuat QR demo.
  static const String qrisAsset = 'assets/images/qris_saya.png';

  static bool get hasAccount => !accountNumber.startsWith('ISI_');

  /// Nomor VA simulasi: kode awal + nomor urut pesanan + 8 digit akhir rekeningmu.
  static String vaFor(int seq) {
    final digits = accountNumber.replaceAll(RegExp(r'\D'), '');
    final padded = digits.padLeft(8, '0');
    final tail = padded.substring(padded.length - 8);
    final raw = '$vaPrefix${seq.toString().padLeft(2, '0')}$tail';
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(raw[i]);
    }
    return buf.toString();
  }
}