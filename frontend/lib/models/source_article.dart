/// Artikel dari sumber luar: aplikasi hanya menampilkan judul, ringkasan
/// singkat, dan tautan ke artikel aslinya.
class SourceArticle {
  final String title;
  final String source; // nama penerbit
  final String url; // alamat artikel asli
  final String summary; // ringkasan singkat (kata-kata sendiri)
  final String image; // gambar sampul di aplikasi

  const SourceArticle({
    required this.title,
    required this.source,
    required this.url,
    required this.summary,
    required this.image,
  });
}