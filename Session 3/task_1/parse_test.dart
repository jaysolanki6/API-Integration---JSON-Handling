
import 'dart:convert';
import 'product.dart';

void main() {
  String jsonData = '''
  {
    "id": 1,
    "title": "Essence Mascara Lash Princess",
    "price": 9.99,
    "category": "beauty",
    "thumbnail": "https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp"
  }
  ''';

  Map<String, dynamic> json = jsonDecode(jsonData);

  Product product = Product.fromJson(json);

  print('Product ID: ${product.id}');
  print('Title: ${product.title}');
  print('Price: ${product.price}');
  print('Category: ${product.category}');
  print('Thumbnail: ${product.thumbnail}');
}
