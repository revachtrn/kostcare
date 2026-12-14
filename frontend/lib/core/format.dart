/// Mengubah 75000 menjadi "Rp 75.000".
String rupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh: "Rab, 26 Nov 2026".
String tanggalLengkap(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Contoh: "26 Nov".
String tanggalSingkat(DateTime d) => '${d.day} ${_bulan[d.month - 1]}';

/// Contoh: "26 Nov, 09.00" dari slot "09.00 - 11.00".
String jadwalSingkat(DateTime d, String slot) =>
    '${tanggalSingkat(d)}, ${slot.split(' - ').first}';