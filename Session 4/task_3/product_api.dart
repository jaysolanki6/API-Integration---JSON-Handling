
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

const double inrPerUnit = 83;

Future<void> fetchAndPrintProducts() async {
  final response = await http.get(
    Uri.parse('https://dummyjson.com/products?limit=10'),
  );

  print('Status Code: ${response.statusCode}');
  print('Body Length: ${response.body.length}');
  print('First 150 Characters:');
  print(response.body.substring(
    0,
    response.body.length > 150 ? 150 : response.body.length,
  ));
}

Future<void> fetchProductsPage({
  required int limit,
  required int skip,
}) async {
  final url = Uri.https(
    'dummyjson.com',
    '/products',
    {
      'limit': '$limit',
      'skip': '$skip',
    },
  );

  final response = await http.get(url);

  print('Status Code: ${response.statusCode}');
  print('First 60 Characters:');
  print(response.body.substring(
    0,
    response.body.length > 60 ? 60 : response.body.length,
  ));
}

Future<List<Product>> fetchProducts() async {
  final response = await http.get(
    Uri.parse('https://dummyjson.com/products?limit=30'),
  );

  final Map<String, dynamic> data = jsonDecode(response.body);

  final List<dynamic> productsJson = data['products'];

  List<Product> products = productsJson
      .map((json) => Product.fromJson(json))
      .toList();

  return products;
}

void printCatalogueSummary(List<Product> products) {
  int noBrandCount =
      products.where((product) => product.brand == null).length;

  Product bestRated = products.reduce(
    (a, b) => a.rating > b.rating ? a : b,
  );

  print('========== CATALOGUE SUMMARY ==========');
  print('Total Products: ${products.length}');
  print('Products Without Brand: $noBrandCount');
  print('Best Rated Product: ${bestRated.title}');
  print('Best Rating: ${bestRated.rating}');

  print('========== PRODUCT PRICE LIST ==========');

  for (var product in products) {
    double inrPrice = product.price * inrPerUnit;
    print('${product.title} - ₹${inrPrice.toStringAsFixed(2)}');
  }
}

Future<List<Product>> searchProducts(String query) async {
  final url = Uri.https(
    'dummyjson.com',
    '/products/search',
    {'q': query},
  );

  final response = await http.get(url);

  final Map<String, dynamic> data = jsonDecode(response.body);

  final List<dynamic> productsJson = data['products'];

  return productsJson
      .map((json) => Product.fromJson(json))
      .toList();
}
