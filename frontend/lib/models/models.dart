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