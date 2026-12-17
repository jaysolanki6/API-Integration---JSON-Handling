
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';
import 'api_client.dart';

const double inrPerUnit = 83;

// Fetch and print products
Future<void> fetchAndPrintProducts() async {
  final products = await fetchProducts();

  for (final product in products) {
    print('ID: ${product.id}');
    print('Title: ${product.title}');
    print('Price: ${product.price}');
    print('----------------------');
  }
}

// Fetch products with pagination
Future<List<Product>> fetchProductsPage({
  int limit = 10,
  int skip = 0,
}) async {
  final uri = Uri.https(
    'dummyjson.com',
    '/products',
    {
      'limit': '$limit',
      'skip': '$skip',
    },
  );

  final response = await getChecked(uri);
  final data = jsonDecode(response.body);

  return (data['products'] as List)
      .map((item) => Product.fromJson(item))
      .toList();
}

// Fetch 30 products
Future<List<Product>> fetchProducts() async {
  final uri = Uri.parse(
    'https://dummyjson.com/products?limit=30',
  );

  final response = await getChecked(uri);
  final data = jsonDecode(response.body);

  return (data['products'] as List)
      .map((item) => Product.fromJson(item))
      .toList();
}

// Print catalogue summary
void printCatalogueSummary(List<Product> products) {
  print('========== CATALOGUE SUMMARY ==========');
  print('Total Products: ${products.length}');

  final noBrandCount =
      products.where((product) => product.brand == null).length;

  print('Products without brand: $noBrandCount');

  if (products.isNotEmpty) {
    final bestRated = products.reduce(
      (a, b) => a.rating > b.rating ? a : b,
    );

    print('Best Rated Product: ${bestRated.title}');
    print('Rating: ${bestRated.rating}');
  }

  print('---------- Product List ----------');

  for (final product in products) {
    print(
      '${product.title} - ₹${(product.price * inrPerUnit).toStringAsFixed(2)}',
    );
  }

  print('=======================================');
}

// Search products
Future<List<Product>> searchProducts(String query) async {
  final uri = Uri.https(
    'dummyjson.com',
    '/products/search',
    {'q': query},
  );

  final response = await getChecked(uri);
  final data = jsonDecode(response.body);

  return (data['products'] as List)
      .map((item) => Product.fromJson(item))
      .toList();
}
