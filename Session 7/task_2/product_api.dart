
import 'dart:convert';

import 'product.dart';
import 'api_client.dart';
import 'product_cache.dart';

const double inrPerUnit = 83;

Future<void> fetchAndPrintProducts() async {
  final products = await fetchProducts();

  for (final product in products) {
    print('ID: ${product.id}');
    print('Title: ${product.title}');
    print('Price: ${product.price}');
    print('----------------------');
  }
}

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

Future<List<Product>> searchProducts(
  String query, {
  bool forceRefresh = false,
}) async {
  final cacheKey = query.trim().toLowerCase();

  final cachedResult = ProductCache.cache[cacheKey];

  if (!forceRefresh &&
      cachedResult != null &&
      DateTime.now().difference(cachedResult.savedAt) <
          const Duration(minutes: 2)) {
    print('CACHE HIT: $cacheKey');
    return cachedResult.products;
  }

  print('NETWORK: $cacheKey');

  final uri = Uri.https(
    'dummyjson.com',
    '/products/search',
    {'q': cacheKey},
  );

  final response = await getChecked(uri);
  final data = jsonDecode(response.body);

  final products = (data['products'] as List)
      .map((item) => Product.fromJson(item))
      .toList();

  ProductCache.cache[cacheKey] = CachedResult(
    products: products,
    savedAt: DateTime.now(),
  );

  return products;
}
