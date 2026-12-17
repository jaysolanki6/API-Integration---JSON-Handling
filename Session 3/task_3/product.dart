
class Product {
  int id;
  String title;
  double price;
  String category;
  String thumbnail;
  double rating;
  List<String> tags;
  String? brand;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.thumbnail,
    required this.rating,
    required this.tags,
    this.brand,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      thumbnail: json['thumbnail'] as String,
      rating: (json['rating'] as num).toDouble(),
      tags: List<String>.from(json['tags']),
      brand: json['brand'] as String?,
    );
  }
}
