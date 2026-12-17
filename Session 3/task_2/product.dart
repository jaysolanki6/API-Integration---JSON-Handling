
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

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
    Uri.parse('https://dummyjson.com/products?limit=20'),
  );

  final Map<String, dynamic> data = jsonDecode(response.body);

  final List<dynamic> productsJson = data['products'];

  List<Product> products = productsJson
      .map((json) => Product.fromJson(json))
      .toList();

  return products;
}
