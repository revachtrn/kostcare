class Review {
  final String name;
  final String date;
  final int rating;
  final String text;

  const Review({
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
  });
}

class ReviewStats {
  final double average;
  final int count;
  final Map<int, int> distribution; // jumlah bintang -> banyak ulasan

  const ReviewStats(this.average, this.count, this.distribution);

  factory ReviewStats.from(List<Review> list) {
    final dist = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    var sum = 0;
    for (final r in list) {
      dist[r.rating] = (dist[r.rating] ?? 0) + 1;
      sum += r.rating;
    }
    final avg = list.isEmpty ? 0.0 : sum / list.length;
    return ReviewStats(avg, list.length, dist);
  }

  String get averageText => count == 0 ? '-' : average.toStringAsFixed(1);

  double percent(int star) =>
      count == 0 ? 0 : (distribution[star] ?? 0) / count;
}