
import 'product.dart';

class CachedResult {
  final List<Product> products;
  final DateTime savedAt;

  CachedResult({
    required this.products,
    required this.savedAt,
  });
}

class ProductCache {
  static final Map<String, CachedResult> cache = {};
}
